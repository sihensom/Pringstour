import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:pringstour/config/api_config.dart';

/// API Service untuk komunikasi dengan backend Node.js
class ApiService {
  static const Duration timeout = Duration(seconds: 30);

  static String get baseUrl {
    return ApiConfig.baseUrl;
  }

  /// GET request
  static Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeout);
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// POST request
  static Future<Map<String, dynamic>> post(
      String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl$endpoint'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(timeout);
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// PUT request
  static Future<Map<String, dynamic>> put(
      String endpoint, Map<String, dynamic> body) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl$endpoint'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(timeout);
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// DELETE request
  static Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(timeout);
      return _handleResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  static Map<String, dynamic> _handleResponse(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return body;
      } else {
        return {
          'success': false,
          'message': body['message'] ?? 'Terjadi kesalahan',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Gagal memproses response'};
    }
  }

  static Map<String, dynamic> _handleError(dynamic error) {
    // Pesan error yang simpel dan user-friendly
    if (error is SocketException ||
        error.toString().contains('TimeoutException') ||
        error.toString().contains('Connection refused')) {
      return {
        'success': false,
        'message':
            'Tidak dapat terhubung ke server. Pastikan Anda terhubung ke internet.',
      };
    }
    return {
      'success': false,
      'message': 'Terjadi kesalahan. Silakan coba lagi.'
    };
  }
}
