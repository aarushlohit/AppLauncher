import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _usernameKey = 'user_name';
  static const String _isFirstLaunchKey = 'is_first_launch';

  static StorageService? _instance;
  late SharedPreferences _prefs;

  StorageService._();

  static Future<StorageService> getInstance() async {
    if (_instance == null) {
      _instance = StorageService._();
      await _instance!._init();
    }
    return _instance!;
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Username operations
  Future<void> saveUsername(String name) async {
    await _prefs.setString(_usernameKey, name);
    await _prefs.setBool(_isFirstLaunchKey, false);
  }

  String? getUsername() {
    return _prefs.getString(_usernameKey);
  }

  bool isFirstLaunch() {
    return _prefs.getBool(_isFirstLaunchKey) ?? true;
  }

  Future<void> clearUsername() async {
    await _prefs.remove(_usernameKey);
  }

  // Generic operations
  Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  String? getString(String key) {
    return _prefs.getString(key);
  }

  Future<void> setBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  bool? getBool(String key) {
    return _prefs.getBool(key);
  }

  Future<void> setInt(String key, int value) async {
    await _prefs.setInt(key, value);
  }

  int? getInt(String key) {
    return _prefs.getInt(key);
  }

  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
