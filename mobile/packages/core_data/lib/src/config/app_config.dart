/// Runtime configuration injected via --dart-define.
class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'SAARTHI_API_BASE_URL',
    defaultValue: 'https://saarthi-worker.chiragbhandarkar780.workers.dev',
  );

  static const String appVersion = '0.1.0';
}
