import 'package:nexora_app/core/error/failures.dart';
import 'package:nexora_app/core/network/api_exception.dart';

/// Maps any exception to a typed [Failure].
class ErrorHandler {
  static Failure handle(Object error) {
    if (error is ApiException) {
      final code = error.statusCode;
      if (code == 401) return const AuthFailure('Session expired. Please log in again.');
      if (code == 403) return const BannedFailure();
      if (code == 404) return const ServerFailure('Resource not found.', statusCode: 404);
      if (code != null && code >= 500) {
        return ServerFailure('Server error. Please try again later.', statusCode: code);
      }
      return ServerFailure(error.message, statusCode: code);
    }
    if (error is Exception) {
      final msg = error.toString();
      if (msg.contains('SocketException') || msg.contains('Connection')) {
        return const NetworkFailure('No internet connection. Please check your network.');
      }
    }
    return UnknownFailure(error.toString());
  }
}
