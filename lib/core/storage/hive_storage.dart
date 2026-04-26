import 'package:hive_flutter/hive_flutter.dart';

/// Manages all Hive boxes used in the app.
class HiveStorage {
  static late Box<dynamic> _sessionBox;
  static late Box<dynamic> _preferencesBox;
  static late Box<dynamic> _draftsBox;

  /// Call once in main.dart before runApp()
  static Future<void> init() async {
    await Hive.initFlutter();
    _sessionBox = await Hive.openBox<dynamic>('e2ee_sessions');
    _preferencesBox = await Hive.openBox<dynamic>('preferences');
    _draftsBox = await Hive.openBox<dynamic>('drafts');
  }

  static Box<dynamic> get sessionBox => _sessionBox;
  static Box<dynamic> get preferencesBox => _preferencesBox;
  static Box<dynamic> get draftsBox => _draftsBox;

  static Future<void> closeAll() async {
    await Hive.close();
  }
}
