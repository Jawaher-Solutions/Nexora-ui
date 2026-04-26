import 'package:nexora_app/core/config/env.dart';

/// App-wide constants derived from env or hardcoded.
class AppConstants {
  AppConstants._();

  // ── API ────────────────────────────────────────────────────────────────────
  static String get baseUrl => Env.apiUrl;
  static const String apiVersion = '/api/v1';

  // ── Pagination ─────────────────────────────────────────────────────────────
  static const int defaultPageSize = 20;
  static const int shortFeedPageSize = 10;
  static const int preloadAheadCount = 2;

  // ── Video Upload ───────────────────────────────────────────────────────────
  static const int maxVideoSizeBytes = 500 * 1024 * 1024; // 500 MB
  static const Duration uploadTimeout = Duration(minutes: 10);

  // ── Tokens ─────────────────────────────────────────────────────────────────
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';

  // ── E2EE ───────────────────────────────────────────────────────────────────
  static const String identityPrivateKeyKey = 'e2ee_identity_private';
  static const String identityPublicKeyKey = 'e2ee_identity_public';
  static const String signedPreKeyPrivateKey = 'e2ee_signed_pre_private';
  static const String signedPreKeyPublicKey = 'e2ee_signed_pre_public';
  static const String signedPreKeyIdKey = 'e2ee_signed_pre_id';
  static const int oneTimePreKeyCount = 10;
  static const int preKeyRefillThreshold = 3;
  static const Duration signedPreKeyRotationInterval = Duration(days: 7);

  // ── Hive Boxes ─────────────────────────────────────────────────────────────
  static const String e2eeSessionBox = 'e2ee_sessions';
  static const String preferencesBox = 'preferences';
  static const String draftsBox = 'drafts';

  // ── Search ─────────────────────────────────────────────────────────────────
  static const Duration searchDebounce = Duration(milliseconds: 300);

  // ── Messages ───────────────────────────────────────────────────────────────
  static const Duration messagePollInterval = Duration(seconds: 5);

  // ── Performance ────────────────────────────────────────────────────────────
  static const Duration splashDuration = Duration(seconds: 2);
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
