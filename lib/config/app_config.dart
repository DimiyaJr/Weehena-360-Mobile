/// Application configuration and feature flags.
class AppConfig {
  AppConfig._();

  /// Set to false when connecting to the live Supabase/API backend.
  static const bool useMockData = true;

  /// Base API URL — replace with your Supabase Edge Functions or REST gateway.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://your-project.supabase.co/functions/v1',
  );

  static const String appName = 'Weehena Farms';
  static const int apiTimeoutSeconds = 30;
  static const int maxRetryAttempts = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  static const String hiveBoxCache = 'api_cache';
  static const String hiveBoxOffline = 'offline_data';
}
