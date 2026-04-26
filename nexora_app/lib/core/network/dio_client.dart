import 'package:dio/dio.dart';
import 'package:nexora_app/core/config/config.dart';
import 'package:nexora_app/core/storage/secure_storage.dart';

class DioClient {
  DioClient(this._storage) {
    _dio = Dio(
      BaseOptions(
        baseUrl: '${AppConstants.baseUrl}${AppConstants.apiVersion}',
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        contentType: 'application/json',
      ),
    );

    _dio.interceptors.add(JwtInterceptor(_dio, _storage));

    if (Env.isDevelopment) {
      _dio.interceptors.add(
        LogInterceptor(responseBody: true, requestBody: true),
      );
    }
  }

  late final Dio _dio;
  final SecureStorage _storage;

  Dio get dio => _dio;
}

class JwtInterceptor extends Interceptor {
  JwtInterceptor(this._dio, this._storage);

  final Dio _dio;
  final SecureStorage _storage;
  bool _isRefreshing = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _storage.read(key: AppConstants.accessTokenKey);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401 || _isRefreshing) {
      return handler.next(err);
    }

    _isRefreshing = true;
    try {
      final refreshToken = await _storage.read(key: AppConstants.refreshTokenKey);
      if (refreshToken == null) throw Exception('No refresh token');

      final refreshDio = Dio(
        BaseOptions(
          baseUrl: '${AppConstants.baseUrl}${AppConstants.apiVersion}',
        ),
      );
      final response = await refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      final data = response.data;
      if (response.statusCode == 200 && data != null) {
        final inner = data['data'] as Map<String, dynamic>;
        final newAccessToken = inner['accessToken'] as String;
        final newRefreshToken = inner['refreshToken'] as String;

        await _storage.write(
          key: AppConstants.accessTokenKey,
          value: newAccessToken,
        );
        await _storage.write(
          key: AppConstants.refreshTokenKey,
          value: newRefreshToken,
        );

        err.requestOptions.headers['Authorization'] = 'Bearer $newAccessToken';
        final cloneReq = await _dio.fetch<dynamic>(err.requestOptions);
        return handler.resolve(cloneReq);
      }
    } catch (_) {
      await _storage.deleteAll();
      // AppRouter.router.go('/login'); // Added when GoRouter is set up
    } finally {
      _isRefreshing = false;
    }

    handler.next(err);
  }
}
