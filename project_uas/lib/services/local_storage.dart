import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const _keyName = 'user_name';
  static const _keyEmail = 'user_email';
  static const _keyPhone = 'user_phone';
  static const _keyIsLoggedIn = 'is_logged_in';

  Future<void> saveSession({
    required String name,
    required String email,
    required String phone,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, name);
    await prefs.setString(_keyEmail, email);
    await prefs.setString(_keyPhone, phone);
    await prefs.setBool(_keyIsLoggedIn, true);
  }

  Future<Map<String, String>?> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
    if (!isLoggedIn) return null;

    final name = prefs.getString(_keyName);
    final email = prefs.getString(_keyEmail);
    final phone = prefs.getString(_keyPhone);
    if (name == null || email == null) return null;

    return {
      'name': name,
      'email': email,
      'phone': phone ?? '-',
    };
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyName);
    await prefs.remove(_keyEmail);
    await prefs.remove(_keyPhone);
    await prefs.setBool(_keyIsLoggedIn, false);
  }
}
