import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nexora_app/core/router/main_shell_screen.dart';
import 'package:nexora_app/core/router/routes.dart';
import 'package:nexora_app/features/auth/presentation/providers/auth_notifier.dart';
import 'package:nexora_app/features/auth/presentation/screens/login_screen.dart';
import 'package:nexora_app/features/auth/presentation/screens/register_screen.dart';
import 'package:nexora_app/features/auth/presentation/screens/splash_screen.dart';

// Placeholder for screens to be built in later phases
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(child: Text(title)),
      );
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorFeedKey = GlobalKey<NavigatorState>(debugLabel: 'feed');
final _shellNavigatorSearchKey = GlobalKey<NavigatorState>(debugLabel: 'search');
final _shellNavigatorAlertsKey = GlobalKey<NavigatorState>(debugLabel: 'alerts');
final _shellNavigatorProfileKey = GlobalKey<NavigatorState>(debugLabel: 'profile');

class _GoRouterRefreshNotifier extends ChangeNotifier {
  _GoRouterRefreshNotifier(Ref ref) {
    _subscription = ref.listen(authNotifierProvider, (_, __) => notifyListeners());
  }
  late final ProviderSubscription _subscription;
  
  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _GoRouterRefreshNotifier(ref);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = ref.read(authNotifierProvider);
      if (authState.isLoading) return null;

      final isAuth = authState.value != null;
      final isGoingToAuth = state.uri.path == AppRoutes.login || 
                            state.uri.path == AppRoutes.register ||
                            state.uri.path == AppRoutes.splash;

      if (!isAuth && !isGoingToAuth) {
        return AppRoutes.login;
      }

      if (isAuth && isGoingToAuth) {
        return AppRoutes.feed;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      // Upload is full screen, outside the shell
      GoRoute(
        path: AppRoutes.upload,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PlaceholderScreen(title: 'Upload (Phase 7)'),
      ),
      // Stateful shell for bottom navigation
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShellScreen(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            navigatorKey: _shellNavigatorFeedKey,
            routes: [
              GoRoute(
                path: AppRoutes.feed,
                builder: (context, state) => const PlaceholderScreen(title: 'Feed (Phase 5)'),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorSearchKey,
            routes: [
              GoRoute(
                path: AppRoutes.search,
                builder: (context, state) => const PlaceholderScreen(title: 'Search (Phase 11)'),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorAlertsKey,
            routes: [
              GoRoute(
                path: AppRoutes.notifications,
                builder: (context, state) => const PlaceholderScreen(title: 'Notifications (Phase 9)'),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorProfileKey,
            routes: [
              GoRoute(
                path: AppRoutes.myProfile,
                builder: (context, state) => const PlaceholderScreen(title: 'Profile (Phase 8)'),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
