import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nexora_app/core/router/routes.dart';

class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _uploadBarIndex = 2;

  void _onTap(BuildContext context, int index) {
    if (index == _uploadBarIndex) {
      // Upload is a full-screen route, not a tab
      context.push(AppRoutes.upload);
      return;
    }

    // Adjust index because Upload is at _uploadBarIndex but doesn't have a branch
    final branchIndex = index > _uploadBarIndex ? index - 1 : index;
    navigationShell.goBranch(
      branchIndex,
      initialLocation: branchIndex == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Current index in the BottomNavigationBar needs to account for the center + button
    int currentIndex = navigationShell.currentIndex;
    if (currentIndex >= _uploadBarIndex) currentIndex += 1;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (i) => _onTap(context, i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Feed',
          ),
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Search',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_box_outlined, size: 32),
            label: 'Upload',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            selectedIcon: Icon(Icons.notifications),
            label: 'Alerts',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
