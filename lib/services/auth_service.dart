import 'api_service.dart';
import 'token_storage.dart';

// Mock data mode - set to true to use mock data instead of API
const bool _useMockData = true;

// Mock users database
final List<Map<String, String>> _mockUsers = [];

/// Login, Register, Logout, House operatsiyalari
class AuthService {
  // ── Register ──────────────────────────────────────────
  static Future<AuthResult> register({
    required String name,
    required String username,
    required String password,
  }) async {
    if (_useMockData) {
      await Future.delayed(const Duration(milliseconds: 500));

      // Check if username exists
      final existing = _mockUsers
          .where((u) => u['username'] == username.toLowerCase())
          .firstOrNull;
      if (existing != null) {
        return AuthResult.fail('Bu username band');
      }

      // Create new user
      final userId = DateTime.now().millisecondsSinceEpoch.toString();
      _mockUsers.add({
        'id': userId,
        'name': name,
        'username': username.toLowerCase(),
        'password': password,
      });

      // Save to token storage
      final token = 'mock_token_$userId';
      await TokenStorage.saveToken(token);
      await TokenStorage.saveUserInfo(
        userId: userId,
        name: name,
        username: username.toLowerCase(),
        houseId: null,
        houseName: null,
      );

      return AuthResult.ok(
        token: token,
        userId: userId,
        name: name,
        username: username.toLowerCase(),
        houseId: null,
        houseName: null,
      );
    }

    final res = await ApiService.post('/auth/register', {
      'name': name.trim(),
      'username': username.trim().toLowerCase(),
      'password': password,
    });

    if (!res.success) {
      if (res.isConflict) return AuthResult.fail('Bu username band');
      return AuthResult.fail(res.error ?? 'Ro\'yxatdan o\'tishda xato');
    }

    return _saveAndReturn(res.data);
  }

  // ── Login ─────────────────────────────────────────────
  static Future<AuthResult> login({
    required String username,
    required String password,
  }) async {
    if (_useMockData) {
      await Future.delayed(const Duration(milliseconds: 500));

      // Find user
      final user = _mockUsers
          .where((u) =>
              u['username'] == username.toLowerCase() &&
              u['password'] == password)
          .firstOrNull;

      if (user == null) {
        return AuthResult.fail('Login yoki parol noto\'g\'ri');
      }

      final token = 'mock_token_${user['id']}';
      await TokenStorage.saveToken(token);
      await TokenStorage.saveUserInfo(
        userId: user['id']!,
        name: user['name']!,
        username: user['username']!,
        houseId: null,
        houseName: null,
      );

      return AuthResult.ok(
        token: token,
        userId: user['id']!,
        name: user['name']!,
        username: user['username']!,
        houseId: null,
        houseName: null,
      );
    }

    final res = await ApiService.post('/auth/login', {
      'username': username.trim().toLowerCase(),
      'password': password,
    });

    if (!res.success) {
      if (res.isUnauthorized)
        return AuthResult.fail('Login yoki parol noto\'g\'ri');
      return AuthResult.fail(res.error ?? 'Kirishda xato');
    }

    return _saveAndReturn(res.data);
  }

  // ── Get current user ──────────────────────────────────
  static Future<AuthResult> getMe() async {
    if (_useMockData) {
      await Future.delayed(const Duration(milliseconds: 300));
      final userId = await TokenStorage.getUserId();
      final name = await TokenStorage.getUserName();
      final username = await TokenStorage.getUsername();
      final houseId = await TokenStorage.getHouseId();
      final houseName = await TokenStorage.getHouseName();

      if (userId == null) {
        return AuthResult.fail('Foydalanuvchi topilmadi');
      }
      return AuthResult.ok(
        token: (await TokenStorage.getToken()) ?? '',
        userId: userId,
        name: name ?? '',
        username: username ?? '',
        houseId: houseId,
        houseName: houseName,
      );
    }

    final res = await ApiService.get('/auth/me', auth: true);

    if (!res.success) {
      if (res.isUnauthorized) {
        await TokenStorage.clear();
        return AuthResult.fail('Sessiya tugadi, qayta kiring');
      }
      return AuthResult.fail(res.error ?? 'Xato');
    }

    final user = res.data['user'] as Map<String, dynamic>;
    await TokenStorage.saveUserInfo(
      userId: user['id'].toString(),
      name: user['name'].toString(),
      username: user['username'].toString(),
      houseId: user['houseId']?.toString(),
      houseName: user['houseName']?.toString(),
    );

    return AuthResult.ok(
      token: (await TokenStorage.getToken()) ?? '',
      userId: user['id'].toString(),
      name: user['name'].toString(),
      username: user['username'].toString(),
      houseId: user['houseId']?.toString(),
      houseName: user['houseName']?.toString(),
    );
  }

  // ── Logout ────────────────────────────────────────────
  static Future<void> logout() async {
    if (!_useMockData) {
      try {
        await ApiService.post('/auth/logout', {}, auth: true);
      } catch (_) {}
    }
    await TokenStorage.clear();
  }

  // ── Create House ──────────────────────────────────────
  static Future<HouseResult> createHouse({required String name}) async {
    if (_useMockData) {
      await Future.delayed(const Duration(milliseconds: 500));

      final houseId = DateTime.now().millisecondsSinceEpoch.toString();
      final inviteCode = _generateInviteCode();

      await TokenStorage.saveHouseId(houseId, name);

      return HouseResult.ok(
        houseId: houseId,
        houseName: name,
        inviteCode: inviteCode,
      );
    }

    final res = await ApiService.post('/houses', {'name': name}, auth: true);

    if (!res.success)
      return HouseResult.fail(res.error ?? 'Uy yaratishda xato');

    final house = res.data['house'] as Map<String, dynamic>;
    await TokenStorage.saveHouseId(
      house['id'].toString(),
      house['name'].toString(),
    );

    return HouseResult.ok(
      houseId: house['id'].toString(),
      houseName: house['name'].toString(),
      inviteCode: house['inviteCode'].toString(),
    );
  }

  // ── Join House ────────────────────────────────────────
  static Future<HouseResult> joinHouse({required String inviteCode}) async {
    if (_useMockData) {
      await Future.delayed(const Duration(milliseconds: 500));

      // For demo, accept any code that starts with "DEMO" or is 6 chars
      if (inviteCode.length < 4) {
        return HouseResult.fail('Taklif kodi noto\'g\'ri');
      }

      final houseId = DateTime.now().millisecondsSinceEpoch.toString();
      final houseName = 'Demo Uy';

      await TokenStorage.saveHouseId(houseId, houseName);

      return HouseResult.ok(
        houseId: houseId,
        houseName: houseName,
        inviteCode: inviteCode.toUpperCase(),
      );
    }

    final res = await ApiService.post(
      '/houses/join',
      {'inviteCode': inviteCode.trim().toUpperCase()},
      auth: true,
    );

    if (!res.success) {
      if (res.isNotFound) return HouseResult.fail('Taklif kodi topilmadi');
      return HouseResult.fail(res.error ?? 'Uyga qo\'shilishda xato');
    }

    final house = res.data['house'] as Map<String, dynamic>;
    await TokenStorage.saveHouseId(
      house['id'].toString(),
      house['name'].toString(),
    );

    return HouseResult.ok(
      houseId: house['id'].toString(),
      houseName: house['name'].toString(),
      inviteCode: house['inviteCode'].toString(),
    );
  }

  // ── Helpers ───────────────────────────────────────────
  static Future<bool> isLoggedIn() => TokenStorage.hasToken();

  static String _generateInviteCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = DateTime.now().millisecondsSinceEpoch;
    return List.generate(6, (i) => chars[(random + i * 7) % chars.length])
        .join();
  }

  static Future<AuthResult> _saveAndReturn(dynamic data) async {
    final token = data['token'] as String?;
    final user = data['user'] as Map<String, dynamic>?;

    if (token == null || user == null) {
      return AuthResult.fail('Server javobi noto\'g\'ri');
    }

    await TokenStorage.saveToken(token);
    await TokenStorage.saveUserInfo(
      userId: user['id'].toString(),
      name: user['name'].toString(),
      username: user['username'].toString(),
      houseId: user['houseId']?.toString(),
      houseName: user['houseName']?.toString(),
    );

    return AuthResult.ok(
      token: token,
      userId: user['id'].toString(),
      name: user['name'].toString(),
      username: user['username'].toString(),
      houseId: user['houseId']?.toString(),
      houseName: user['houseName']?.toString(),
    );
  }
}

// ── Result models ─────────────────────────────────────

class AuthResult {
  final bool success;
  final String? error;
  final String? token;
  final String? userId;
  final String? name;
  final String? username;
  final String? houseId;
  final String? houseName;

  const AuthResult._({
    required this.success,
    this.error,
    this.token,
    this.userId,
    this.name,
    this.username,
    this.houseId,
    this.houseName,
  });

  factory AuthResult.ok({
    required String token,
    required String userId,
    required String name,
    required String username,
    String? houseId,
    String? houseName,
  }) =>
      AuthResult._(
        success: true,
        token: token,
        userId: userId,
        name: name,
        username: username,
        houseId: houseId,
        houseName: houseName,
      );

  factory AuthResult.fail(String error) =>
      AuthResult._(success: false, error: error);

  bool get hasHouse => houseId != null && houseId!.isNotEmpty;
}

class HouseResult {
  final bool success;
  final String? error;
  final String? houseId;
  final String? houseName;
  final String? inviteCode;

  const HouseResult._({
    required this.success,
    this.error,
    this.houseId,
    this.houseName,
    this.inviteCode,
  });

  factory HouseResult.ok({
    required String houseId,
    required String houseName,
    required String inviteCode,
  }) =>
      HouseResult._(
        success: true,
        houseId: houseId,
        houseName: houseName,
        inviteCode: inviteCode,
      );

  factory HouseResult.fail(String error) =>
      HouseResult._(success: false, error: error);
}
