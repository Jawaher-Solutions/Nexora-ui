import 'package:flutter/material.dart';

class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.username,
    this.avatarUrl,
    this.radius = 24.0,
  });

  final String username;
  final String? avatarUrl;
  final double radius;

  String get _initials {
    if (username.trim().isEmpty) return '?';
    return username.trim().characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
      foregroundColor: Theme.of(context).colorScheme.primary,
      backgroundImage: avatarUrl != null ? NetworkImage(avatarUrl!) : null,
      child: avatarUrl == null
          ? Text(
              _initials,
              style: TextStyle(
                fontSize: radius * 0.8,
                fontWeight: FontWeight.bold,
              ),
            )
          : null,
    );
  }
}
