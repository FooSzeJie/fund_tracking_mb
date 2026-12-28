import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_env.dart';

/// Fallback bundled version when running outside Android/iOS (e.g. widget tests).
/// Keep in sync with `version:` in pubspec.yaml.
class AppVersionInfo {
  const AppVersionInfo._();

  static const String version = '1.0.1';
  static const int buildNumber = 2;
}

/// Public GitHub repository hosting Android release APKs under GitHub Releases.
class AppUpdateConfig {
  const AppUpdateConfig._();

  static const String githubOwner = 'FooSzeJie';
  static const String githubRepo = 'fund_tracking_mb';

  static String get latestReleaseEndpoint =>
      'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest';

  static String get releasesPageUrl =>
      'https://github.com/$githubOwner/$githubRepo/releases';
}

enum AppUpdateStatus {
  idle,
  checking,
  upToDate,
  updateAvailable,
  downloading,
  readyToInstall,
  permissionRequired,
  error,
}

enum AppUpdateErrorKind {
  checkFailed,
  downloadFailed,
  installFailed,
}

enum ApkInstallOutcome {
  launched,
  permissionRequired,
  failed,
}

class InstalledAppInfo {
  const InstalledAppInfo({
    required this.version,
    required this.buildNumber,
    this.supportedAbis = const [],
  });

  final String version;
  final int buildNumber;
  final List<String> supportedAbis;
}

class AppUpdateState {
  const AppUpdateState({
    this.status = AppUpdateStatus.idle,
    this.currentVersion = AppVersionInfo.version,
    this.buildNumber = AppVersionInfo.buildNumber,
    this.latestVersion,
    this.releaseNotes,
    this.apkDownloadUrl,
    this.apkFileName,
    this.apkSizeBytes,
    this.releasePageUrl,
    this.downloadedApkPath,
    this.downloadProgress,
    this.errorKind,
    this.checkedAt,
  });

  final AppUpdateStatus status;
  final String currentVersion;
  final int buildNumber;
  final String? latestVersion;
  final String? releaseNotes;
  final String? apkDownloadUrl;
  final String? apkFileName;
  final int? apkSizeBytes;
  final String? releasePageUrl;
  final String? downloadedApkPath;
  final double? downloadProgress;
  final AppUpdateErrorKind? errorKind;
  final DateTime? checkedAt;

  bool get isChecking => status == AppUpdateStatus.checking;
  bool get isDownloading => status == AppUpdateStatus.downloading;
  bool get hasDownloadedApk =>
      downloadedApkPath != null && downloadedApkPath!.isNotEmpty;

  int get downloadPercent =>
      downloadProgress == null ? 0 : (downloadProgress!.clamp(0.0, 1.0) * 100).round();

  AppUpdateState copyWith({
    AppUpdateStatus? status,
    String? currentVersion,
    int? buildNumber,
    String? latestVersion,
    String? releaseNotes,
    String? apkDownloadUrl,
    String? apkFileName,
    int? apkSizeBytes,
    String? releasePageUrl,
    String? downloadedApkPath,
    double? downloadProgress,
    bool clearDownloadProgress = false,
    AppUpdateErrorKind? errorKind,
    bool clearError = false,
    DateTime? checkedAt,
  }) {
    return AppUpdateState(
      status: status ?? this.status,
      currentVersion: currentVersion ?? this.currentVersion,
      buildNumber: buildNumber ?? this.buildNumber,
      latestVersion: latestVersion ?? this.latestVersion,
      releaseNotes: releaseNotes ?? this.releaseNotes,
      apkDownloadUrl: apkDownloadUrl ?? this.apkDownloadUrl,
      apkFileName: apkFileName ?? this.apkFileName,
      apkSizeBytes: apkSizeBytes ?? this.apkSizeBytes,
      releasePageUrl: releasePageUrl ?? this.releasePageUrl,
      downloadedApkPath: downloadedApkPath ?? this.downloadedApkPath,
      downloadProgress: clearDownloadProgress
          ? null
          : (downloadProgress ?? this.downloadProgress),
      errorKind: clearError ? null : (errorKind ?? this.errorKind),
      checkedAt: checkedAt ?? this.checkedAt,
    );
  }
}

class AppUpdateCheckResponse {
  const AppUpdateCheckResponse({
    required this.latestVersion,
    this.releaseNotes,
    this.apkDownloadUrl,
    this.apkFileName,
    this.apkSizeBytes,
    this.releasePageUrl,
  });

  final String latestVersion;
  final String? releaseNotes;
  final String? apkDownloadUrl;
  final String? apkFileName;
  final int? apkSizeBytes;
  final String? releasePageUrl;
}

/// Platform bridge backed by `MainActivity.kt` MethodChannel for real installed
/// version info, private cache directory, Android APK installer, and browser fallback.
abstract class AppUpdaterPlatform {
  Future<InstalledAppInfo> getInstalledAppInfo();
  Future<String?> getUpdateCacheDir();
  Future<ApkInstallOutcome> installApk(String filePath);
  Future<bool> openUrl(String url);
}

class MethodChannelAppUpdaterPlatform implements AppUpdaterPlatform {
  const MethodChannelAppUpdaterPlatform();

  static const MethodChannel _channel =
      MethodChannel('personal_finance_tracking/app_updater');

  @override
  Future<InstalledAppInfo> getInstalledAppInfo() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('getAppInfo');
      if (raw != null) {
        final version = (raw['version'] as String?)?.trim();
        final build = (raw['buildNumber'] as num?)?.toInt();
        final abis = (raw['supportedAbis'] as List<dynamic>?)
                ?.whereType<String>()
                .toList() ??
            const <String>[];
        return InstalledAppInfo(
          version: (version != null && version.isNotEmpty)
              ? version
              : AppVersionInfo.version,
          buildNumber: build ?? AppVersionInfo.buildNumber,
          supportedAbis: abis,
        );
      }
    } on MissingPluginException {
      // Fallback for non-Android targets and widget tests.
    } on PlatformException {
      // Fallback to bundled constant.
    }
    return const InstalledAppInfo(
      version: AppVersionInfo.version,
      buildNumber: AppVersionInfo.buildNumber,
    );
  }

  @override
  Future<String?> getUpdateCacheDir() async {
    try {
      return await _channel.invokeMethod<String>('getUpdateCacheDir');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<ApkInstallOutcome> installApk(String filePath) async {
    try {
      final result = await _channel.invokeMethod<String>(
        'installApk',
        <String, dynamic>{'filePath': filePath},
      );
      return switch (result) {
        'launched' => ApkInstallOutcome.launched,
        'permission_required' => ApkInstallOutcome.permissionRequired,
        _ => ApkInstallOutcome.failed,
      };
    } on MissingPluginException {
      return ApkInstallOutcome.failed;
    } on PlatformException {
      return ApkInstallOutcome.failed;
    }
  }

  @override
  Future<bool> openUrl(String url) async {
    try {
      final ok = await _channel.invokeMethod<bool>(
        'openUrl',
        <String, dynamic>{'url': url},
      );
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}

/// Abstracts version check + APK download so tests can inject deterministic stubs.
abstract class AppUpdateChecker {
  /// Returns `null` when no release has been published on GitHub yet (HTTP 404).
  Future<AppUpdateCheckResponse?> fetchLatestRelease({
    List<String> supportedAbis = const [],
  });

  Future<void> downloadApk({
    required String url,
    required String savePath,
    required void Function(int received, int total) onProgress,
    CancelToken? cancelToken,
  });
}

class GitHubReleaseUpdateChecker implements AppUpdateChecker {
  GitHubReleaseUpdateChecker({
    Dio? dio,
    this.githubOwner = AppUpdateConfig.githubOwner,
    this.githubRepo = AppUpdateConfig.githubRepo,
  }) : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 15),
                headers: const {
                  'Accept': 'application/vnd.github+json',
                  'X-GitHub-Api-Version': '2022-11-28',
                  'User-Agent': 'PersonalFinanceTracking-Mobile',
                },
              ),
            );

  final Dio _dio;
  final String githubOwner;
  final String githubRepo;

  String get _latestReleaseEndpoint =>
      'https://api.github.com/repos/$githubOwner/$githubRepo/releases/latest';

  String get _releasesPageUrl =>
      'https://github.com/$githubOwner/$githubRepo/releases';

  @override
  Future<AppUpdateCheckResponse?> fetchLatestRelease({
    List<String> supportedAbis = const [],
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        _latestReleaseEndpoint,
      );
      final data = response.data;
      if (data == null) return null;

      final tagName = (data['tag_name'] as String? ?? '').trim();
      final normalizedVersion = AppUpdateNotifier.normalizeVersion(tagName);
      if (normalizedVersion.isEmpty) return null;

      final releaseNotes = (data['body'] as String?)?.trim();
      final releasePageUrl =
          (data['html_url'] as String?)?.trim() ?? _releasesPageUrl;

      final assets = (data['assets'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();
      final selectedApk = _selectBestApkAsset(assets, supportedAbis);

      return AppUpdateCheckResponse(
        latestVersion: normalizedVersion,
        releaseNotes:
            (releaseNotes != null && releaseNotes.isNotEmpty) ? releaseNotes : null,
        apkDownloadUrl: selectedApk?['browser_download_url'] as String?,
        apkFileName: selectedApk?['name'] as String?,
        apkSizeBytes: (selectedApk?['size'] as num?)?.toInt(),
        releasePageUrl: releasePageUrl,
      );
    } on DioException catch (e) {
      // GitHub returns 404 when a public repository has no published releases yet.
      if (e.response?.statusCode == 404) {
        return null;
      }
      rethrow;
    }
  }

  /// Picks the best APK from GitHub release assets:
  /// 1) ABI-matched APK (respecting device priority order like `arm64-v8a`),
  /// 2) Universal APK (no ABI suffix),
  /// 3) First available `.apk`.
  static Map<String, dynamic>? _selectBestApkAsset(
    List<Map<String, dynamic>> assets,
    List<String> supportedAbis,
  ) {
    final apks = assets.where((asset) {
      final name = (asset['name'] as String? ?? '').toLowerCase();
      final url = (asset['browser_download_url'] as String? ?? '').toLowerCase();
      return name.endsWith('.apk') && url.startsWith('https://');
    }).toList();

    if (apks.isEmpty) return null;

    for (final abi in supportedAbis) {
      final abiLower = abi.toLowerCase();
      for (final apk in apks) {
        final name = (apk['name'] as String? ?? '').toLowerCase();
        if (name.contains(abiLower)) {
          return apk;
        }
      }
    }

    const abiMarkers = ['arm64-v8a', 'armeabi-v7a', 'x86_64', 'x86'];
    for (final apk in apks) {
      final name = (apk['name'] as String? ?? '').toLowerCase();
      final isAbiSpecific = abiMarkers.any(name.contains);
      if (!isAbiSpecific) {
        return apk;
      }
    }

    return apks.first;
  }

  @override
  Future<void> downloadApk({
    required String url,
    required String savePath,
    required void Function(int received, int total) onProgress,
    CancelToken? cancelToken,
  }) async {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') {
      throw ArgumentError('Only HTTPS APK download URLs are permitted.');
    }

    final targetFile = File(savePath);
    final partFile = File('$savePath.part');
    final parentDir = targetFile.parent;

    if (!await parentDir.exists()) {
      await parentDir.create(recursive: true);
    }

    // Remove older cached APKs so storage does not grow across releases.
    await for (final entity in parentDir.list()) {
      if (entity is File &&
          (entity.path.endsWith('.apk') || entity.path.endsWith('.part'))) {
        try {
          await entity.delete();
        } catch (_) {
          // Ignore locked/stale cache cleanup failures.
        }
      }
    }

    try {
      await _dio.download(
        url,
        partFile.path,
        cancelToken: cancelToken,
        deleteOnError: true,
        options: Options(
          receiveTimeout: const Duration(minutes: 5),
          followRedirects: true,
          maxRedirects: 5,
        ),
        onReceiveProgress: onProgress,
      );
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      await partFile.rename(targetFile.path);
    } catch (_) {
      if (await partFile.exists()) {
        try {
          await partFile.delete();
        } catch (_) {}
      }
      rethrow;
    }
  }
}

final appUpdaterPlatformProvider = Provider<AppUpdaterPlatform>(
  (ref) => const MethodChannelAppUpdaterPlatform(),
);

final appUpdateCheckerProvider = Provider<AppUpdateChecker>((ref) {
  final env = ref.watch(appEnvProvider);
  return GitHubReleaseUpdateChecker(
    githubOwner: env.githubOwner,
    githubRepo: env.githubRepo,
  );
});

class AppUpdateNotifier extends Notifier<AppUpdateState> {
  List<String> _supportedAbis = const [];
  bool _loadedPlatformInfo = false;
  CancelToken? _activeCancelToken;

  @override
  AppUpdateState build() {
    ref.onDispose(() {
      _activeCancelToken?.cancel('Provider disposed');
      _activeCancelToken = null;
    });
    unawaited(_ensureInstalledInfoLoaded());
    return const AppUpdateState();
  }

  /// Extracts a clean dot-separated version from tags like `v1.2.0` or `release-1.2.0+3`.
  static String normalizeVersion(String raw) {
    final match = RegExp(r'(\d+(?:\.\d+)+)').firstMatch(raw.trim());
    return match?.group(1) ?? '';
  }

  /// Compares dot-separated semantic versions (e.g. `1.0.0` vs `1.1.0`).
  static bool isNewerVersion(String latest, String current) {
    final normLatest = normalizeVersion(latest);
    final normCurrent = normalizeVersion(current);
    if (normLatest.isEmpty || normCurrent.isEmpty) return false;

    final latestParts =
        normLatest.split('.').map((s) => int.tryParse(s) ?? 0).toList();
    final currentParts =
        normCurrent.split('.').map((s) => int.tryParse(s) ?? 0).toList();
    final maxLen = latestParts.length > currentParts.length
        ? latestParts.length
        : currentParts.length;
    for (var i = 0; i < maxLen; i++) {
      final l = i < latestParts.length ? latestParts[i] : 0;
      final c = i < currentParts.length ? currentParts[i] : 0;
      if (l != c) return l > c;
    }
    return false;
  }

  static String? formatFileSize(int? bytes) {
    if (bytes == null || bytes <= 0) return null;
    const kb = 1024.0;
    const mb = kb * 1024.0;
    if (bytes >= mb) {
      return '${(bytes / mb).toStringAsFixed(1)} MB';
    }
    return '${(bytes / kb).round()} KB';
  }

  Future<void> _ensureInstalledInfoLoaded() async {
    if (_loadedPlatformInfo) return;
    _loadedPlatformInfo = true;
    final info = await ref.read(appUpdaterPlatformProvider).getInstalledAppInfo();
    _supportedAbis = info.supportedAbis;
    if (info.version != state.currentVersion ||
        info.buildNumber != state.buildNumber) {
      state = state.copyWith(
        currentVersion: info.version,
        buildNumber: info.buildNumber,
      );
    }
  }

  Future<AppUpdateState> checkForUpdates() async {
    if (state.isChecking || state.isDownloading) return state;

    await _ensureInstalledInfoLoaded();
    state = state.copyWith(
      status: AppUpdateStatus.checking,
      clearError: true,
      clearDownloadProgress: true,
    );

    try {
      final checker = ref.read(appUpdateCheckerProvider);
      final response = await checker.fetchLatestRelease(
        supportedAbis: _supportedAbis,
      );
      if (response == null) {
        state = state.copyWith(
          status: AppUpdateStatus.upToDate,
          latestVersion: state.currentVersion,
          checkedAt: DateTime.now(),
          clearError: true,
        );
        return state;
      }

      final hasUpdate = isNewerVersion(
        response.latestVersion,
        state.currentVersion,
      );
      state = state.copyWith(
        status: hasUpdate
            ? AppUpdateStatus.updateAvailable
            : AppUpdateStatus.upToDate,
        latestVersion: response.latestVersion,
        releaseNotes: response.releaseNotes,
        apkDownloadUrl: response.apkDownloadUrl,
        apkFileName: response.apkFileName,
        apkSizeBytes: response.apkSizeBytes,
        releasePageUrl: response.releasePageUrl,
        checkedAt: DateTime.now(),
        clearError: true,
      );
    } catch (_) {
      state = state.copyWith(
        status: AppUpdateStatus.error,
        errorKind: AppUpdateErrorKind.checkFailed,
        checkedAt: DateTime.now(),
      );
    }
    return state;
  }

  /// Downloads the release APK into app cache with live progress, then triggers
  /// Android's native Package Installer automatically.
  Future<AppUpdateState> downloadAndInstallUpdate() async {
    if (state.isDownloading) return state;

    final platform = ref.read(appUpdaterPlatformProvider);
    final apkUrl = state.apkDownloadUrl;
    if (apkUrl == null || apkUrl.isEmpty) {
      final fallbackUrl = state.releasePageUrl ?? AppUpdateConfig.releasesPageUrl;
      await platform.openUrl(fallbackUrl);
      return state;
    }

    final cacheDir = await platform.getUpdateCacheDir();
    if (cacheDir == null || cacheDir.isEmpty) {
      // Non-Android platform (e.g. iOS): open the GitHub Release page directly.
      final fallbackUrl = state.releasePageUrl ?? apkUrl;
      await platform.openUrl(fallbackUrl);
      return state;
    }

    final safeVersion =
        normalizeVersion(state.latestVersion ?? 'latest').replaceAll('.', '_');
    final savePath = '$cacheDir${Platform.pathSeparator}pft_v$safeVersion.apk';

    final cancelToken = CancelToken();
    _activeCancelToken = cancelToken;

    state = state.copyWith(
      status: AppUpdateStatus.downloading,
      downloadProgress: 0.0,
      clearError: true,
    );

    try {
      await ref.read(appUpdateCheckerProvider).downloadApk(
        url: apkUrl,
        savePath: savePath,
        cancelToken: cancelToken,
        onProgress: (received, total) {
          if (cancelToken.isCancelled) return;
          final effectiveTotal = total > 0 ? total : (state.apkSizeBytes ?? -1);
          final progress = effectiveTotal > 0
              ? (received / effectiveTotal).clamp(0.0, 1.0)
              : null;
          state = state.copyWith(
            status: AppUpdateStatus.downloading,
            downloadProgress: progress,
            clearDownloadProgress: progress == null,
          );
        },
      );

      _activeCancelToken = null;
      state = state.copyWith(
        status: AppUpdateStatus.readyToInstall,
        downloadedApkPath: savePath,
        downloadProgress: 1.0,
        clearError: true,
      );
      return await installDownloadedApk();
    } on DioException catch (e) {
      _activeCancelToken = null;
      if (e.type == DioExceptionType.cancel) {
        state = state.copyWith(
          status: AppUpdateStatus.updateAvailable,
          clearDownloadProgress: true,
          clearError: true,
        );
        return state;
      }
      state = state.copyWith(
        status: AppUpdateStatus.error,
        errorKind: AppUpdateErrorKind.downloadFailed,
        clearDownloadProgress: true,
      );
      return state;
    } catch (_) {
      _activeCancelToken = null;
      state = state.copyWith(
        status: AppUpdateStatus.error,
        errorKind: AppUpdateErrorKind.downloadFailed,
        clearDownloadProgress: true,
      );
      return state;
    }
  }

  void cancelDownload() {
    if (!state.isDownloading) return;
    _activeCancelToken?.cancel('Cancelled by user');
    _activeCancelToken = null;
    state = state.copyWith(
      status: AppUpdateStatus.updateAvailable,
      clearDownloadProgress: true,
      clearError: true,
    );
  }

  Future<AppUpdateState> installDownloadedApk() async {
    final path = state.downloadedApkPath;
    if (path == null || path.isEmpty) {
      return downloadAndInstallUpdate();
    }

    final outcome = await ref.read(appUpdaterPlatformProvider).installApk(path);
    switch (outcome) {
      case ApkInstallOutcome.launched:
        state = state.copyWith(
          status: AppUpdateStatus.readyToInstall,
          clearError: true,
        );
      case ApkInstallOutcome.permissionRequired:
        state = state.copyWith(
          status: AppUpdateStatus.permissionRequired,
          clearError: true,
        );
      case ApkInstallOutcome.failed:
        state = state.copyWith(
          status: AppUpdateStatus.error,
          errorKind: AppUpdateErrorKind.installFailed,
        );
    }
    return state;
  }
}

final appUpdateProvider = NotifierProvider<AppUpdateNotifier, AppUpdateState>(
  AppUpdateNotifier.new,
);
