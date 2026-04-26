/// All route path constants for GoRouter.
abstract class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String feed = '/feed';
  static const String longFeed = '/feed/long';
  static const String videoPlayer = '/video/:id';
  static const String upload = '/upload';
  static const String myProfile = '/profile';
  static const String editProfile = '/profile/edit';
  static const String userProfile = '/user/:id';
  static const String notifications = '/notifications';
  static const String conversations = '/messages';
  static const String chat = '/messages/:userId';
  static const String search = '/search';
  static const String followers = '/followers/:userId';
  static const String following = '/following/:userId';

  // Helpers to build paths with parameters
  static String videoPlayerPath(String videoId) => '/video/$videoId';
  static String userProfilePath(String userId) => '/user/$userId';
  static String chatPath(String userId) => '/messages/$userId';
  static String followersPath(String userId) => '/followers/$userId';
  static String followingPath(String userId) => '/following/$userId';
}
