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
    _repository = ref.watch(authRepositoryProvider);
    _e2eeService = ref.watch(e2eeServiceProvider);
    return _checkSession();
  }

  Future<User?> _checkSession() async {
    try {
      final token = await ref.read(secureStorageProvider).read(key: 'access_token');
      if (token == null) return null;
      return await _repository.getMe();
    } catch (_) {
      // If /me fails or tokens are invalid, clear everything
      await ref.read(secureStorageProvider).deleteAll();
      return null;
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
      // 1. Generate keys
      final identityPair = await _e2eeService.generateKeyPair();
      await _e2eeService.saveIdentityKeyPair(identityPair);

      final identityPubKeyBytes = await _e2eeService.getIdentityPublicKeyBytes();
      if (identityPubKeyBytes == null) {
        throw Exception('Failed to get public key bytes');
      }

      // 2. Register with Identity Public Key
      final result = await _repository.register(
        username: username,
        email: email,
        password: password,
        publicKey: base64Encode(identityPubKeyBytes),
      );

      // 3. Generate and upload pre-keys
      // In a real flow, you would call backend endpoints here to upload:
      // - Signed Pre-Key
      // - 10 One-Time Pre-Keys
      // But for this phase, we just generate them.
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
      await ref.read(secureStorageProvider).deleteAll();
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
