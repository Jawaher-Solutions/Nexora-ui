import 'package:dio/dio.dart';

/// Exception thrown for API errors.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  factory ApiException.fromDioError(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;
    String message = 'An unexpected error occurred';

    if (data is Map<String, dynamic>) {
      if (data['message'] != null) {
        message = data['message'].toString();
      } else if (data['error'] != null) {
        final err = data['error'];
        if (err is Map<String, dynamic> && err['message'] != null) {
          message = err['message'].toString();
        } else {
          message = err.toString();
        }
      }
    } else if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout) {
      message = 'Connection timed out. Please try again.';
    } else if (e.type == DioExceptionType.connectionError) {
      message = 'No internet connection.';
    }

    return ApiException(message, statusCode: statusCode);
  }

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

