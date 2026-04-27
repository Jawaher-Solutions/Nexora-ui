import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nexora_app/core/providers/providers.dart';
import 'package:nexora_app/features/auth/domain/entities/user.dart';
import 'package:nexora_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:nexora_app/features/messaging/data/crypto/e2ee_service.dart';

/// Manages auth state (current User) and operations (login, register, logout).
class AuthNotifier extends AsyncNotifier<User?> {
  late final AuthRepository _repository;
  late final E2eeService _e2eeService;

  @override
  Future<User?> build() async {
    _repository = ref.read(authRepositoryProvider);
    _e2eeService = ref.read(e2eeServiceProvider);
    return _checkSession();
  }

  Future<User?> _checkSession() async {
    try {
      final token = await ref.read(secureStorageProvider).read(key: 'access_token');
      if (token == null) return null;
      return await _repository.getMe();
    } catch (e) {
      if (e.toString().contains('401') || e.toString().contains('Unauthorized')) {
        await ref.read(secureStorageProvider).delete(key: 'access_token');
        await ref.read(secureStorageProvider).delete(key: 'refresh_token');
        return null;
      }
      rethrow;
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final result = await _repository.login(email: email, password: password);
      state = AsyncValue.data(result.user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();
    try {
      // 1. Generate keys in memory
      final identityPair = await _e2eeService.generateKeyPair();
      final identityPubKeyBytes = await identityPair.extractPublicKey().then((p) => p.bytes);

      // 2. Register with Identity Public Key
      final result = await _repository.register(
        username: username,
        email: email,
        password: password,
        publicKey: base64Encode(identityPubKeyBytes),
      );

      // 3. Save keys only after successful registration
      await _e2eeService.saveIdentityKeyPair(identityPair);

      // 4. Generate and upload pre-keys
      await _e2eeService.generateSignedPreKey();
      await _e2eeService.generateOneTimePreKeys(10);

      state = AsyncValue.data(result.user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> logout() async {
    state = const AsyncValue.loading();
    try {
      final storage = ref.read(secureStorageProvider);
      final refreshToken = await storage.read(key: 'refresh_token');
      if (refreshToken != null) {
        await _repository.logout(refreshToken);
      }
    } finally {
      await ref.read(secureStorageProvider).delete(key: 'access_token');
      await ref.read(secureStorageProvider).delete(key: 'refresh_token');
      state = const AsyncValue.data(null);
    }
  }
}

final authNotifierProvider = AsyncNotifierProvider<AuthNotifier, User?>(
  AuthNotifier.new,
);

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authNotifierProvider).value;
});
