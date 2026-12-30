import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Accounts saved on this device. Replace with the server API when available.
class AccountStore {
  static const _keyPrefix = 'yumly_account_v1_';

  /// Returns the account of this phone number, or null if not registered.
  static Future<Map<String, dynamic>?> find(String phone) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_keyPrefix${phone.trim()}');
    if (raw == null) return null;
    return Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  /// Saves a new account. Only a salted hash of the password is stored.
  static Future<void> create({
    required String phone,
    required String name,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final random = Random.secure();
    final salt = base64Encode(List.generate(16, (_) => random.nextInt(256)));
    await prefs.setString(
      '$_keyPrefix${phone.trim()}',
      jsonEncode({
        'name': name.trim(),
        'salt': salt,
        'passwordHash': hashPassword(password, salt),
      }),
    );
  }

  static String hashPassword(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();
}
