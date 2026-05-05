/// Application configuration loaded from `--dart-define-from-file` at build time.
///
/// All environment-specific values flow through this class.
/// NEVER hardcode URLs, API keys, or flavor-specific behaviour anywhere else.
///
/// Initialized once in `main_<flavor>.dart` and exposed via Riverpod.
library;

/// Three supported environments.
enum AppFlavor {
  /// Local development — points to dev backend, debug UI overlays, verbose logs.
  dev,

  /// Pre-production — production-like backend, real auth flows, internal users.
  staging,

  /// Production — released to end users.
  prod,
}

/// Selected backend provider. Determined by the bootstrap script and
/// passed via `--dart-define`. Defaults to firebase if absent.
enum BackendProvider {
  /// Firebase (Auth + Firestore + Crashlytics + Remote Config).
  firebase,

  /// Supabase (Auth + Postgres + Realtime + Storage).
  supabase,
}

/// Immutable, build-time application configuration.
class AppConfig {
  /// Construct an [AppConfig].
  ///
  /// All values must be supplied at compile time via `--dart-define-from-file`.
  const AppConfig({
    required this.flavor,
    required this.backend,
    required this.apiBaseUrl,
    required this.appName,
    required this.sentryDsn,
    required this.enableCrashReporting,
    required this.enableAnalytics,
    required this.enableDebugTools,
  });

  /// Build the config from the active compile-time `--dart-define` values.
  factory AppConfig.fromEnvironment() {
    const flavorRaw = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
    const backendRaw = String.fromEnvironment(
      'BACKEND',
      defaultValue: 'firebase',
    );

    return AppConfig(
      flavor: AppFlavor.values.firstWhere(
        (e) => e.name == flavorRaw,
        orElse: () => AppFlavor.dev,
      ),
      backend: BackendProvider.values.firstWhere(
        (e) => e.name == backendRaw,
        orElse: () => BackendProvider.firebase,
      ),
      apiBaseUrl: const String.fromEnvironment('API_BASE_URL'),
      appName: const String.fromEnvironment(
        'APP_NAME',
        defaultValue: 'Flutter Starter',
      ),
      sentryDsn: const String.fromEnvironment('SENTRY_DSN'),
      enableCrashReporting: const bool.fromEnvironment(
        'ENABLE_CRASH_REPORTING',
      ),
      enableAnalytics: const bool.fromEnvironment('ENABLE_ANALYTICS'),
      enableDebugTools: const bool.fromEnvironment(
        'ENABLE_DEBUG_TOOLS',
        defaultValue: true,
      ),
    );
  }

  /// Active environment.
  final AppFlavor flavor;

  /// Active backend provider.
  final BackendProvider backend;

  /// Base URL for any custom REST backend (empty if unused).
  final String apiBaseUrl;

  /// Display name (used in launcher and AppBar where appropriate).
  final String appName;

  /// Sentry DSN. Empty disables Sentry.
  final String sentryDsn;

  /// Whether Crashlytics / Sentry should report crashes.
  final bool enableCrashReporting;

  /// Whether analytics events should be sent.
  final bool enableAnalytics;

  /// Whether the in-app debug tools (banner, performance overlay) are visible.
  final bool enableDebugTools;

  /// True when running the production flavor.
  bool get isProd => flavor == AppFlavor.prod;

  /// True when running the dev flavor.
  bool get isDev => flavor == AppFlavor.dev;
}
