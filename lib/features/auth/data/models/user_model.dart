import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nexora_app/features/auth/domain/entities/user.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

@freezed
class UserModel with _$UserModel {
  const UserModel._();

  const factory UserModel({
    required String id,
    required String username,
    required String email,
    required String role,
    String? avatarUrl,
    String? bio,
    @Default(0) int followersCount,
    @Default(0) int followingCount,
    @Default(0) int videosCount,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  /// Maps data model → domain entity.
  User toEntity() => User(
        id: id,
        username: username,
        email: email,
        role: role,
        avatarUrl: avatarUrl,
        bio: bio,
        followersCount: followersCount,
        followingCount: followingCount,
        videosCount: videosCount,
      );
}
