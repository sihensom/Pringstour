import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

/// Service untuk mengelola User authentication dan data
class UserService {
  static const String _userIdKey = 'user_id';
  static const String _userNameKey = 'user_name';
  static const String _userEmailKey = 'user_email';

  /// Register user baru
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    return await ApiService.post('/users/register', {
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
    });
  }

  /// Login user
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await ApiService.post('/users/login', {
      'email': email,
      'password': password,
    });

    // Simpan session jika login berhasil
    if (response['success'] == true && response['data'] != null) {
      await _saveSession(response['data']);
    }

    return response;
  }

  /// Get user by ID
  static Future<Map<String, dynamic>> getUserById(int id) async {
    return await ApiService.get('/users/$id');
  }

  /// Update user
  static Future<Map<String, dynamic>> updateUser(int id,
      {String? name, String? phone}) async {
    return await ApiService.put('/users/$id', {
      'name': name,
      'phone': phone,
    });
  }

  /// Simpan session ke SharedPreferences
  static Future<void> _saveSession(Map<String, dynamic> userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_userIdKey, userData['id']);
    await prefs.setString(_userNameKey, userData['name']);
    await prefs.setString(_userEmailKey, userData['email']);
  }

  /// Cek apakah user sudah login
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_userIdKey);
  }

  /// Get current user ID
  static Future<int?> getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userIdKey);
  }

  /// Get current user name
  static Future<String?> getCurrentUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userNameKey);
  }

  /// Get current user email
  static Future<String?> getCurrentUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userEmailKey);
  }

  /// Logout - hapus session
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    await prefs.remove(_userNameKey);
    await prefs.remove(_userEmailKey);
  }
}
