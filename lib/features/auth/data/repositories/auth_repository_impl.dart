import 'package:dio/dio.dart';
import 'package:nexora_app/core/network/api_client.dart';
import 'package:nexora_app/core/network/api_exception.dart';
import 'package:nexora_app/core/config/constants.dart';
import 'package:nexora_app/core/storage/secure_storage.dart';
import 'package:nexora_app/features/auth/data/models/auth_response.dart';
import 'package:nexora_app/features/auth/data/models/user_model.dart';
import 'package:nexora_app/features/auth/domain/entities/auth_result.dart';
import 'package:nexora_app/features/auth/domain/entities/user.dart';
import 'package:nexora_app/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required ApiClient apiClient,
    required SecureStorage secureStorage,
  })  : _apiClient = apiClient,
        _secureStorage = secureStorage;

  final ApiClient _apiClient;
  final SecureStorage _secureStorage;

  @override
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final res = await _apiClient.login({'email': email, 'password': password});
      final auth = AuthResponse.fromJson(res.data as Map<String, dynamic>);
      await _saveTokens(auth.accessToken, auth.refreshToken);
      return auth.toResult();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  @override
  Future<AuthResult> register({
    required String username,
    required String email,
    required String password,
    required String publicKey,
  }) async {
    try {
      final res = await _apiClient.register({
        'username': username,
        'email': email,
        'password': password,
        'publicKey': publicKey,
      });
      final auth = AuthResponse.fromJson(res.data as Map<String, dynamic>);
      await _saveTokens(auth.accessToken, auth.refreshToken);
      return auth.toResult();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  @override
  Future<AuthResult> refreshToken(String refreshToken) async {
    try {
      final res = await _apiClient.refresh(refreshToken);
      final data = res.data as Map<String, dynamic>;
      final accessToken = data['accessToken'] as String;
      final newRefresh = data['refreshToken'] as String;
      await _saveTokens(accessToken, newRefresh);

      final meRes = await _apiClient.getMe();
      final userModel = UserModel.fromJson(meRes.data as Map<String, dynamic>);
      return AuthResult(
        user: userModel.toEntity(),
        accessToken: accessToken,
        refreshToken: newRefresh,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  @override
  Future<void> logout(String refreshToken) async {
    try {
      await _apiClient.logout(refreshToken);
    } catch (e) {
      // Swallowing errors to ensure local logout completes
    } finally {
      await _secureStorage.deleteAll();
    }
  }

  @override
  Future<User> getMe() async {
    try {
      final res = await _apiClient.getMe();
      final userModel = UserModel.fromJson(res.data as Map<String, dynamic>);
      return userModel.toEntity();
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> _saveTokens(String accessToken, String refreshToken) async {
    await _secureStorage.write(key: AppConstants.accessTokenKey, value: accessToken);
    await _secureStorage.write(key: AppConstants.refreshTokenKey, value: refreshToken);
  }
}
