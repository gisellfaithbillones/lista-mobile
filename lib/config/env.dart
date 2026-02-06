/// Simple environment config for API base URL.
///
/// - By default it uses the local dev URL: `http://10.0.2.2:8000/api/`
/// - For production, pass dart-defines when building/running:
///   flutter run --dart-define=IS_PROD=true --dart-define=PROD_API_BASE_URL=https://your-prod-api.com/
class Env {
  Env._();

  /// Whether the app is running against production backend.
  static const bool isProd =
      bool.fromEnvironment('IS_PROD', defaultValue: false);

  /// Local development API URL.
  static const String _localBaseUrl = 'http://10.0.2.2:8000/api/';

  /// Production API URL (overridable via dart-define).
  static const String _prodBaseUrl = String.fromEnvironment(
    'PROD_API_BASE_URL',
    defaultValue: 'https://your-prod-api.com/api/', // TODO: replace with real URL
  );

  /// Base URL to use for API calls.
  static String get apiBaseUrl => isProd ? _prodBaseUrl : _localBaseUrl;
}

