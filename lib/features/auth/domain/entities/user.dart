/// Pure Dart domain entity. No Flutter or JSON dependencies.
/// This is what providers and screens work with — never a raw map.
class User {
  const User({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
    this.avatarUrl,
    this.bio,
    this.followersCount = 0,
    this.followingCount = 0,
    this.videosCount = 0,
  });

  final String id;
  final String username;
  final String email;
  final String role;
  final String? avatarUrl;
  final String? bio;
  final int followersCount;
  final int followingCount;
  final int videosCount;

  User copyWith({
    String? id,
    String? username,
    String? email,
    String? role,
    String? avatarUrl,
    String? bio,
    int? followersCount,
    int? followingCount,
    int? videosCount,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      role: role ?? this.role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      videosCount: videosCount ?? this.videosCount,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          username == other.username &&
          email == other.email &&
          role == other.role &&
          avatarUrl == other.avatarUrl &&
          bio == other.bio &&
          followersCount == other.followersCount &&
          followingCount == other.followingCount &&
          videosCount == other.videosCount;

  @override
  int get hashCode => Object.hash(
        id,
        username,
        email,
        role,
        avatarUrl,
        bio,
        followersCount,
        followingCount,
        videosCount,
      );

  @override
  String toString() => 'User(id: $id, username: $username, email: $email)';
}
