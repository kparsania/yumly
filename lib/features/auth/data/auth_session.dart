import 'package:shared_preferences/shared_preferences.dart';

class AuthSession {
  static const _loggedInKey = 'yumly_logged_in_v1';
  static const _phoneKey = 'yumly_user_phone_v1';

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_loggedInKey) ?? false;
  }

  static Future<String?> phone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_phoneKey);
  }

  static Future<void> saveLogin({String? phone}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_loggedInKey, true);
    if (phone != null && phone.trim().isNotEmpty) {
      await prefs.setString(_phoneKey, phone.trim());
    }
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_loggedInKey);
    await prefs.remove(_phoneKey);
  }
}
