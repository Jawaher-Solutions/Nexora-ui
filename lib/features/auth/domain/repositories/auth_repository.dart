import 'package:nexora_app/features/auth/domain/entities/auth_result.dart';
import 'package:nexora_app/features/auth/domain/entities/user.dart';

/// Abstract contract. Providers depend on THIS, not the impl.
/// Swap implementations (REST → GraphQL) without touching any screen.
abstract class AuthRepository {
  /// Logs in and returns tokens + user.
  Future<AuthResult> login({
    required String email,
    required String password,
  });

  /// Registers a new account. Public key uploaded separately by E2eeService.
  Future<AuthResult> register({
    required String username,
    required String email,
    required String password,
    required String publicKey,
  });

  /// Silently refreshes tokens using the stored refresh token.
  Future<AuthResult> refreshToken(String refreshToken);

  /// Logs out on the backend and clears local tokens.
  Future<void> logout(String refreshToken);

  /// Returns the current authenticated user's profile.
  Future<User> getMe();
}
