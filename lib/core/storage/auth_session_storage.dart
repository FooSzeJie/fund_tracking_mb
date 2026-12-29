import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';

/// Persisted authentication session stored encrypted on device.
/// Includes `accessToken` and `refreshToken` fields ready for Spring Boot JWT auth.
class StoredAuthSession {
  const StoredAuthSession({
    required this.isAuthenticated,
    required this.userName,
    required this.userEmail,
    this.userId,
    this.accessToken,
    this.refreshToken,
  });

  final bool isAuthenticated;
  final String userName;
  final String userEmail;
  final String? userId;
  final String? accessToken;
  final String? refreshToken;

  Map<String, dynamic> toJson() => {
        'isAuthenticated': isAuthenticated,
        'userName': userName,
        'userEmail': userEmail,
        'userId': userId,
        'accessToken': accessToken,
        'refreshToken': refreshToken,
      };

  static StoredAuthSession? fromJson(Map<String, dynamic> json) {
    final isAuth = json['isAuthenticated'] as bool?;
    final email = (json['userEmail'] as String?)?.trim();
    final name = (json['userName'] as String?)?.trim();
    if (isAuth == null || email == null || email.isEmpty) {
      return null;
    }
    return StoredAuthSession(
      isAuthenticated: isAuth,
      userName: (name != null && name.isNotEmpty) ? name : email.split('@').first,
      userEmail: email,
      userId: json['userId'] as String?,
      accessToken: json['accessToken'] as String?,
      refreshToken: json['refreshToken'] as String?,
    );
  }
}

/// Persisted user appearance & locale preferences so restarts open with zero flicker.
class StoredUserPreferences {
  const StoredUserPreferences({
    this.themeMode,
    this.localeCode,
    this.baseCurrency,
    this.defaultMonthlyRevenue,
  });

  final ThemeMode? themeMode;
  final String? localeCode;
  final String? baseCurrency;
  final double? defaultMonthlyRevenue;

  StoredUserPreferences copyWith({
    ThemeMode? themeMode,
    String? localeCode,
    String? baseCurrency,
    double? defaultMonthlyRevenue,
  }) {
    return StoredUserPreferences(
      themeMode: themeMode ?? this.themeMode,
      localeCode: localeCode ?? this.localeCode,
      baseCurrency: baseCurrency ?? this.baseCurrency,
      defaultMonthlyRevenue:
          defaultMonthlyRevenue ?? this.defaultMonthlyRevenue,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode?.name,
        'localeCode': localeCode,
        'baseCurrency': baseCurrency,
        'defaultMonthlyRevenue': defaultMonthlyRevenue,
      };

  static StoredUserPreferences fromJson(Map<String, dynamic> json) {
    final rawTheme = json['themeMode'] as String?;
    final themeMode = switch (rawTheme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => null,
    };
    final rawLocale = (json['localeCode'] as String?)?.trim();
    final rawCurrency = (json['baseCurrency'] as String?)?.trim();
    final rawRevenue = (json['defaultMonthlyRevenue'] as num?)?.toDouble();

    return StoredUserPreferences(
      themeMode: themeMode,
      localeCode: (rawLocale == 'en' || rawLocale == 'zh') ? rawLocale : null,
      baseCurrency:
          (rawCurrency != null && rawCurrency.isNotEmpty) ? rawCurrency : null,
      defaultMonthlyRevenue:
          (rawRevenue != null && rawRevenue >= 0) ? rawRevenue : null,
    );
  }
}

/// Encrypted user-scoped snapshot of the last hydrated finance data so
/// authenticated cold starts render immediately while live sync runs.
class StoredFinanceSnapshot {
  const StoredFinanceSnapshot({
    required this.userId,
    required this.data,
  });

  final String userId;
  final Map<String, dynamic> data;

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'data': data,
      };

  static StoredFinanceSnapshot? fromJson(Map<String, dynamic> json) {
    final userId = (json['userId'] as String?)?.trim();
    final data = json['data'];
    if (userId == null || userId.isEmpty || data is! Map<String, dynamic>) {
      return null;
    }
    return StoredFinanceSnapshot(userId: userId, data: data);
  }
}

/// Hydrated synchronously before `runApp` in `main.dart` so frame 1 has zero
/// auth/theme/locale/data flicker.
class AppBootstrapData {
  const AppBootstrapData({
    this.session,
    this.preferences = const StoredUserPreferences(),
    this.snapshot,
  });

  final StoredAuthSession? session;
  final StoredUserPreferences preferences;
  final StoredFinanceSnapshot? snapshot;
}

/// Abstract storage contract so production uses `FlutterSecureStorage` while
/// widget tests can inject a deterministic in-memory store.
abstract class AuthSessionStorage {
  Future<StoredAuthSession?> loadSession();
  Future<void> saveSession(StoredAuthSession session);
  Future<void> clearSession();

  Future<StoredUserPreferences> loadPreferences();
  Future<void> savePreferences(StoredUserPreferences preferences);

  Future<StoredFinanceSnapshot?> loadSnapshot();
  Future<void> saveSnapshot(StoredFinanceSnapshot snapshot);
  Future<void> clearSnapshot();
}

/// Encrypted device storage backed by `flutter_secure_storage` (Android KeyStore / iOS Keychain).
class SecureAuthSessionStorage implements AuthSessionStorage {
  SecureAuthSessionStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(resetOnError: true),
            );

  static const String _sessionKey = 'pft_auth_session_v1';
  static const String _prefsKey = 'pft_user_prefs_v1';
  static const String _snapshotKey = 'pft_finance_snapshot_v1';

  final FlutterSecureStorage _storage;

  @override
  Future<StoredAuthSession?> loadSession() async {
    try {
      final raw = await _storage.read(key: _sessionKey);
      if (raw == null || raw.trim().isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return StoredAuthSession.fromJson(decoded);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    } on FormatException {
      await clearSession();
      return null;
    }
  }

  @override
  Future<void> saveSession(StoredAuthSession session) async {
    try {
      await _storage.write(
        key: _sessionKey,
        value: jsonEncode(session.toJson()),
      );
    } on MissingPluginException {
      // Safe no-op in non-platform test environments.
    } on PlatformException {
      // Ignore transient platform keystore failure rather than crashing UI.
    }
  }

  @override
  Future<void> clearSession() async {
    try {
      await _storage.delete(key: _sessionKey);
    } on MissingPluginException {
      // Safe no-op in non-platform test environments.
    } on PlatformException {
      // Ignore transient platform keystore failure.
    }
  }

  @override
  Future<StoredUserPreferences> loadPreferences() async {
    try {
      final raw = await _storage.read(key: _prefsKey);
      if (raw == null || raw.trim().isEmpty) {
        return const StoredUserPreferences();
      }
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return const StoredUserPreferences();
      }
      return StoredUserPreferences.fromJson(decoded);
    } on MissingPluginException {
      return const StoredUserPreferences();
    } on PlatformException {
      return const StoredUserPreferences();
    } on FormatException {
      return const StoredUserPreferences();
    }
  }

  @override
  Future<void> savePreferences(StoredUserPreferences preferences) async {
    try {
      await _storage.write(
        key: _prefsKey,
        value: jsonEncode(preferences.toJson()),
      );
    } on MissingPluginException {
      // Safe no-op in non-platform test environments.
    } on PlatformException {
      // Ignore transient platform keystore failure.
    }
  }

  @override
  Future<StoredFinanceSnapshot?> loadSnapshot() async {
    try {
      final raw = await _storage.read(key: _snapshotKey);
      if (raw == null || raw.trim().isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return StoredFinanceSnapshot.fromJson(decoded);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    } on FormatException {
      await clearSnapshot();
      return null;
    }
  }

  @override
  Future<void> saveSnapshot(StoredFinanceSnapshot snapshot) async {
    try {
      await _storage.write(
        key: _snapshotKey,
        value: jsonEncode(snapshot.toJson()),
      );
    } on MissingPluginException {
      // Safe no-op in non-platform test environments.
    } on PlatformException {
      // Ignore transient platform keystore failure.
    }
  }

  @override
  Future<void> clearSnapshot() async {
    try {
      await _storage.delete(key: _snapshotKey);
    } on MissingPluginException {
      // Safe no-op in non-platform test environments.
    } on PlatformException {
      // Ignore transient platform keystore failure.
    }
  }
}

/// Deterministic in-memory implementation for unit/widget restart tests.
class InMemoryAuthSessionStorage implements AuthSessionStorage {
  InMemoryAuthSessionStorage({
    StoredAuthSession? initialSession,
    StoredUserPreferences initialPreferences = const StoredUserPreferences(),
    StoredFinanceSnapshot? initialSnapshot,
  })  : _session = initialSession,
        _preferences = initialPreferences,
        _snapshot = initialSnapshot;

  StoredAuthSession? _session;
  StoredUserPreferences _preferences;
  StoredFinanceSnapshot? _snapshot;

  @override
  Future<StoredAuthSession?> loadSession() async => _session;

  @override
  Future<void> saveSession(StoredAuthSession session) async {
    _session = session;
  }

  @override
  Future<void> clearSession() async {
    _session = null;
  }

  @override
  Future<StoredUserPreferences> loadPreferences() async => _preferences;

  @override
  Future<void> savePreferences(StoredUserPreferences preferences) async {
    _preferences = preferences;
  }

  @override
  Future<StoredFinanceSnapshot?> loadSnapshot() async => _snapshot;

  @override
  Future<void> saveSnapshot(StoredFinanceSnapshot snapshot) async {
    _snapshot = snapshot;
  }

  @override
  Future<void> clearSnapshot() async {
    _snapshot = null;
  }
}

final authSessionStorageProvider = Provider<AuthSessionStorage>(
  (ref) => SecureAuthSessionStorage(),
);

/// Overridden in `main.dart` after reading encrypted storage before `runApp`.
/// Remains `null` in isolated widget tests that mount `PersonalFinanceApp` directly.
final appBootstrapDataProvider = Provider<AppBootstrapData?>(
  (ref) => null,
);
