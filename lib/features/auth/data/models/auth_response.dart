import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexora_app/features/auth/data/models/user_model.dart';
import 'package:nexora_app/features/auth/domain/entities/auth_result.dart';

part 'auth_response.freezed.dart';
part 'auth_response.g.dart';

@freezed
class AuthResponse with _$AuthResponse {
  const AuthResponse._();

  const factory AuthResponse({
    required String accessToken,
    required String refreshToken,
    required UserModel user,
  }) = _AuthResponse;

  factory AuthResponse.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseFromJson(json);

  /// Maps data model → domain result.
  AuthResult toResult() => AuthResult(
        user: user.toEntity(),
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
}
