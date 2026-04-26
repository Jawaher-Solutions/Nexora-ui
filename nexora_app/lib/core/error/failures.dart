/// Sealed failure hierarchy — all errors in the app map to one of these.
sealed class Failure {
  const Failure(this.message);
  final String message;
}

/// Network / HTTP errors
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Server returned an error response (4xx / 5xx)
class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});
  final int? statusCode;
}

/// Auth-specific failures
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// User account is banned
class BannedFailure extends Failure {
  const BannedFailure() : super('Your account has been suspended.');
}

/// Local storage / cache failures
class StorageFailure extends Failure {
  const StorageFailure(super.message);
}

/// Crypto / E2EE failures
class CryptoFailure extends Failure {
  const CryptoFailure(super.message);
}

/// Validation failures (client-side)
class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

/// Unknown / unexpected failures
class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unexpected error occurred.']);
}
