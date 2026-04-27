import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nexora_app/core/network/api_client.dart';
import 'package:nexora_app/core/network/dio_client.dart';
import 'package:nexora_app/core/storage/secure_storage.dart';
import 'package:nexora_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:nexora_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:nexora_app/features/messaging/data/crypto/e2ee_service.dart';

// ── Secure Storage ────────────────────────────────────────────────────────────

final flutterSecureStorageProvider = Provider<FlutterSecureStorage>(
  (_) => const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  ),
);

final secureStorageProvider = Provider<SecureStorage>(
  (ref) => SecureStorage(ref.watch(flutterSecureStorageProvider)),
);

// ── Dio / API Client ──────────────────────────────────────────────────────────

final dioClientProvider = Provider<DioClient>(
  (ref) => DioClient(ref.watch(secureStorageProvider)),
);

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.watch(dioClientProvider).dio),
);

// ── Repositories ──────────────────────────────────────────────────────────────

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    apiClient: ref.watch(apiClientProvider),
    secureStorage: ref.watch(secureStorageProvider),
  ),
);

// ── E2EE Service ──────────────────────────────────────────────────────────────

final e2eeServiceProvider = Provider<E2eeService>(
  (ref) => E2eeService(storage: ref.watch(secureStorageProvider)),
);
