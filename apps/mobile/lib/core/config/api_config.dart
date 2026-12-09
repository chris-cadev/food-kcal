import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Api endpoint configuration for the dev-loop.
///
/// Resolution order: `--dart-define=API_BASE_URL` (CI/e2e override) then
/// `.env` (`API_BASE_URL` or `LM_STUDIO_URL`). Empty means local-only mode:
/// the app behaves as before, no network is ever attempted.
class ApiConfig {
  const ApiConfig._();

  /// Base URL of the sync api service, e.g. `http://10.0.2.2:8080`.
  /// Empty when neither dart-define nor `.env` provides one.
  static String get baseUrl {
    const defined = String.fromEnvironment('API_BASE_URL');
    if (defined.trim().isNotEmpty) return defined;
    try {
      return (dotenv.env['API_BASE_URL'] ?? '').trim();
    } catch (_) {
      return '';
    }
  }

  /// LM Studio base URL from `.env` (e.g. `http://192.168.1.10:1234/v1`).
  static String get lmStudioUrl {
    try {
      return (dotenv.env['LM_STUDIO_URL'] ?? '').trim();
    } catch (_) {
      return '';
    }
  }

  /// Whether a sync round may be attempted.
  static bool get hasApi => baseUrl.trim().isNotEmpty;
}
