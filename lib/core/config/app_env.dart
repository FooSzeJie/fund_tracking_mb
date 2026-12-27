import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Build-time environment flavor selected via `--dart-define-from-file=env/dev.json`
/// or `--dart-define-from-file=env/prod.json`.
enum AppFlavor {
  dev,
  prod,
}

/// Typed runtime environment configuration hydrated from compile-time `--dart-define`
/// values (defaults cleanly to `dev` when launched with plain `flutter run`).
class AppEnv {
  const AppEnv({
    required this.flavor,
    required this.apiBaseUrl,
    required this.apiKey,
    required this.enableLogging,
    required this.useMockData,
    required this.githubOwner,
    required this.githubRepo,
  });

  static const String _defaultDevApiUrl = 'http://10.0.2.2:8080/api/v1';
  static const String _defaultProdApiUrl =
      'https://fund-tracking-be.cloud.run/api/v1';
  static const String _defaultDevMobileApiKey = 'pft_mb_dev_local_2026_key';
  static const String _defaultGithubOwner = 'FooSzeJie';
  static const String _defaultGithubRepo = 'fund_tracking_mb';

  /// Reads values passed through `--dart-define` or `--dart-define-from-file`.
  factory AppEnv.fromEnvironment() {
    const rawEnv = String.fromEnvironment('APP_ENV', defaultValue: 'dev');
    const rawApiUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    const rawApiKey = String.fromEnvironment('API_KEY_MOBILE', defaultValue: '');
    const rawLogging =
        String.fromEnvironment('ENABLE_LOGGING', defaultValue: '');
    const rawMock = String.fromEnvironment('USE_MOCK_DATA', defaultValue: '');
    const rawOwner = String.fromEnvironment(
      'GITHUB_OWNER',
      defaultValue: _defaultGithubOwner,
    );
    const rawRepo = String.fromEnvironment(
      'GITHUB_REPO',
      defaultValue: _defaultGithubRepo,
    );

    return AppEnv.parse(
      envName: rawEnv,
      apiBaseUrl: rawApiUrl,
      apiKey: rawApiKey,
      enableLogging: rawLogging,
      useMockData: rawMock,
      githubOwner: rawOwner,
      githubRepo: rawRepo,
    );
  }

  /// Pure parser for deterministic unit testing and explicit overrides.
  factory AppEnv.parse({
    String envName = 'dev',
    String apiBaseUrl = '',
    String apiKey = '',
    String enableLogging = '',
    String useMockData = '',
    String githubOwner = _defaultGithubOwner,
    String githubRepo = _defaultGithubRepo,
  }) {
    final normalizedEnv = envName.trim().toLowerCase();
    final flavor = (normalizedEnv == 'prod' || normalizedEnv == 'production')
        ? AppFlavor.prod
        : AppFlavor.dev;
    final isProd = flavor == AppFlavor.prod;

    final resolvedUrl = _stripTrailingSlash(
      apiBaseUrl.trim().isNotEmpty
          ? apiBaseUrl.trim()
          : (isProd ? _defaultProdApiUrl : _defaultDevApiUrl),
    );
    final resolvedApiKey = apiKey.trim().isNotEmpty
        ? apiKey.trim()
        : (isProd ? '' : _defaultDevMobileApiKey);

    return AppEnv(
      flavor: flavor,
      apiBaseUrl: resolvedUrl,
      apiKey: resolvedApiKey,
      enableLogging: _parseBool(enableLogging, fallback: !isProd),
      useMockData: _parseBool(useMockData, fallback: false),
      githubOwner: githubOwner.trim().isNotEmpty
          ? githubOwner.trim()
          : _defaultGithubOwner,
      githubRepo: githubRepo.trim().isNotEmpty
          ? githubRepo.trim()
          : _defaultGithubRepo,
    );
  }

  final AppFlavor flavor;
  final String apiBaseUrl;
  final String apiKey;
  final bool enableLogging;
  final bool useMockData;
  final String githubOwner;
  final String githubRepo;

  bool get isDev => flavor == AppFlavor.dev;
  bool get isProd => flavor == AppFlavor.prod;
  String get label => isProd ? 'PROD' : 'DEV';

  static String _stripTrailingSlash(String url) {
    var result = url;
    while (result.endsWith('/')) {
      result = result.substring(0, result.length - 1);
    }
    return result;
  }

  static bool _parseBool(String raw, {required bool fallback}) {
    final v = raw.trim().toLowerCase();
    if (v == 'true' || v == '1' || v == 'yes') return true;
    if (v == 'false' || v == '0' || v == 'no') return false;
    return fallback;
  }
}

/// Global environment provider (overrideable in tests).
final appEnvProvider = Provider<AppEnv>((ref) => AppEnv.fromEnvironment());
