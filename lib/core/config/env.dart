import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Reads and validates all required environment variables at startup.
/// Throws [StateError] immediately if any required key is missing.
class Env {
  static String get apiUrl {
    final url = _require('NEXORA_API_URL');
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android && url.contains('127.0.0.1')) {
      return url.replaceAll('127.0.0.1', '10.0.2.2');
    }
    return url;
  }
  static String get environment => _require('NEXORA_ENV');
  static String get appVersion => _require('NEXORA_APP_VERSION');
  static String get firebaseProjectId => _require('FIREBASE_PROJECT_ID');

  static bool get isDevelopment => environment == 'development';
  static bool get isProduction => environment == 'production';

  /// Call once at app startup to validate all required keys exist.
  static void validate() {
    const required = [
      'NEXORA_API_URL',
      'NEXORA_ENV',
      'NEXORA_APP_VERSION',
      'FIREBASE_PROJECT_ID',
    ];
    for (final key in required) {
      if (dotenv.env[key] == null || dotenv.env[key]!.isEmpty) {
        throw StateError('Missing required env variable: $key');
      }
    }
  }

  static String _require(String key) {
    final value = dotenv.env[key];
    if (value == null || value.isEmpty) {
      throw StateError('Missing required env variable: $key');
    }
    return value;
  }
}
