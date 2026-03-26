import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'token_storage.dart';

/// Barcha HTTP so'rovlar shu sinf orqali o'tadi.
/// Base URL ni serveringiz manziliga o'zgartiring.
class ApiService {
  // ── Sozlash ─────────────────────────────────────────────
  // Android emulator uchun: http://10.0.2.2:3000/api
  // iOS simulator uchun:    http://localhost:3000/api
  // Haqiqiy qurilma uchun:  http://SERVERINGIZ_IP:3000/api
  static const String baseUrl = 'http://10.0.2.2:3000/api';

  static const Duration _timeout = Duration(seconds: 15);

  // ── Header ─────────────────────────────────────────────
  static Future<Map<String, String>> _headers({bool auth = false}) async {
    final h = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final token = await TokenStorage.getToken();
      if (token != null) h['Authorization'] = 'Bearer $token';
    }
    return h;
  }

  // ── GET ────────────────────────────────────────────────
  static Future<ApiResponse> get(
    String path, {
    bool auth = true,
    Map<String, String>? query,
  }) async {
    try {
      var uri = Uri.parse('$baseUrl$path');
      if (query != null) uri = uri.replace(queryParameters: query);
      final res = await http
          .get(uri, headers: await _headers(auth: auth))
          .timeout(_timeout);
      return _handle(res);
    } on SocketException {
      return ApiResponse.err('Internet ulanishi yo\'q');
    } catch (e) {
      return ApiResponse.err('Xato: $e');
    }
  }

  // ── POST ───────────────────────────────────────────────
  static Future<ApiResponse> post(
    String path,
    Map<String, dynamic> body, {
    bool auth = false,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl$path'),
            headers: await _headers(auth: auth),
            body: jsonEncode(body),
          )
          .timeout(_timeout);
      return _handle(res);
    } on SocketException {
      return ApiResponse.err('Internet ulanishi yo\'q');
    } catch (e) {
      return ApiResponse.err('Xato: $e');
    }
  }

  // ── PUT ────────────────────────────────────────────────
  static Future<ApiResponse> put(
    String path,
    Map<String, dynamic> body, {
    bool auth = true,
  }) async {
    try {
      final res = await http
          .put(
            Uri.parse('$baseUrl$path'),
            headers: await _headers(auth: auth),
            body: jsonEncode(body),
          )
          .timeout(_timeout);
      return _handle(res);
    } on SocketException {
      return ApiResponse.err('Internet ulanishi yo\'q');
    } catch (e) {
      return ApiResponse.err('Xato: $e');
    }
  }

  // ── PATCH ──────────────────────────────────────────────
  static Future<ApiResponse> patch(
    String path,
    Map<String, dynamic> body, {
    bool auth = true,
  }) async {
    try {
      final res = await http
          .patch(
            Uri.parse('$baseUrl$path'),
            headers: await _headers(auth: auth),
            body: jsonEncode(body),
          )
          .timeout(_timeout);
      return _handle(res);
    } on SocketException {
      return ApiResponse.err('Internet ulanishi yo\'q');
    } catch (e) {
      return ApiResponse.err('Xato: $e');
    }
  }

  // ── DELETE ─────────────────────────────────────────────
  static Future<ApiResponse> delete(
    String path, {
    bool auth = true,
  }) async {
    try {
      final res = await http
          .delete(
            Uri.parse('$baseUrl$path'),
            headers: await _headers(auth: auth),
          )
          .timeout(_timeout);
      return _handle(res);
    } on SocketException {
      return ApiResponse.err('Internet ulanishi yo\'q');
    } catch (e) {
      return ApiResponse.err('Xato: $e');
    }
  }

  // ── Response handler ────────────────────────────────────
  static ApiResponse _handle(http.Response res) {
    dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(res.bodyBytes));
    } catch (_) {
      decoded = {'message': res.body};
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return ApiResponse.ok(decoded, statusCode: res.statusCode);
    }

    final msg = decoded is Map
        ? (decoded['message'] ?? decoded['error'] ?? 'Server xatosi')
        : 'Server xatosi';

    return ApiResponse.err(msg.toString(), statusCode: res.statusCode);
  }
}

// ── ApiResponse ─────────────────────────────────────────
class ApiResponse {
  final bool success;
  final dynamic data;
  final String? error;
  final int? statusCode;

  const ApiResponse._({
    required this.success,
    this.data,
    this.error,
    this.statusCode,
  });

  factory ApiResponse.ok(dynamic data, {int? statusCode}) =>
      ApiResponse._(success: true, data: data, statusCode: statusCode);

  factory ApiResponse.err(String msg, {int? statusCode}) =>
      ApiResponse._(success: false, error: msg, statusCode: statusCode);

  bool get isUnauthorized => statusCode == 401;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
}
