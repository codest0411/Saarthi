/// Runtime configuration injected via --dart-define.
class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'SAARTHI_API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8787',
  );

  static const String appVersion = '0.1.0';
}
