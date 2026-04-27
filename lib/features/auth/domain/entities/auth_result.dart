import 'package:nexora_app/features/auth/domain/entities/user.dart';

/// Domain-layer result returned by AuthRepository.
/// Lives in domain — no data or Flutter dependencies.
class AuthResult {
  const AuthResult({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });

  final User user;
  final String accessToken;
  final String refreshToken;
}
