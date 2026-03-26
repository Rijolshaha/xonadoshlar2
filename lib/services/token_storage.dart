import 'package:shared_preferences/shared_preferences.dart';

/// JWT token va user ma'lumotlarini qurilmada saqlash
class TokenStorage {
  static const _keyToken = 'auth_token';
  static const _keyUserId = 'user_id';
  static const _keyUserName = 'user_name';
  static const _keyUsername = 'username';
  static const _keyHouseId = 'house_id';
  static const _keyHouseName = 'house_name';

  // ── Token ─────────────────────────────────────────────
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  static Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  // ── User info ─────────────────────────────────────────
  static Future<void> saveUserInfo({
    required String userId,
    required String name,
    required String username,
    String? houseId,
    String? houseName,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserId, userId);
    await prefs.setString(_keyUserName, name);
    await prefs.setString(_keyUsername, username);
    if (houseId != null) await prefs.setString(_keyHouseId, houseId);
    if (houseName != null) await prefs.setString(_keyHouseName, houseName);
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserId);
  }

  static Future<String?> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName);
  }

  static Future<String?> getUsername() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUsername);
  }

  static Future<String?> getHouseId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyHouseId);
  }

  static Future<String?> getHouseName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyHouseName);
  }

  static Future<void> saveHouseId(String houseId, String houseName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyHouseId, houseId);
    await prefs.setString(_keyHouseName, houseName);
  }

  // ── Clear (logout) ────────────────────────────────────
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyUserName);
    await prefs.remove(_keyUsername);
    await prefs.remove(_keyHouseId);
    await prefs.remove(_keyHouseName);
  }
}
