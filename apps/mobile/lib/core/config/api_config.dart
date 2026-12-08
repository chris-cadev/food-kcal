/// Api endpoint configuration for the dev-loop.
///
/// `API_BASE_URL` arrives via `--dart-define` (mise tasks inject it per
/// environment). Empty means local-only mode: the app behaves exactly as
/// before, no network is ever attempted. No host, port or IP is hardcoded
/// here: the value is resolved when the dev task is invoked.
class ApiConfig {
  const ApiConfig._();

  /// Base URL of the sync api service, e.g. `http://10.0.2.2:8080`.
  /// Empty when no `--dart-define=API_BASE_URL` was passed.
  static const String baseUrl = String.fromEnvironment('API_BASE_URL');

  /// Whether a sync round may be attempted.
  static bool get hasApi => baseUrl.trim().isNotEmpty;
}
