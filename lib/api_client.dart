import 'dart:convert';

import 'package:cap_egitim/app_config.dart';
import 'package:http/http.dart' as http;

class CapApiClient {
  CapApiClient({String? baseUrl, this.timeout = const Duration(seconds: 8)})
    : baseUrl = baseUrl ?? AppConfig.apiBaseUrl;

  final String baseUrl;
  final Duration timeout;

  Future<Map<String, dynamic>> login({
    required String role,
    required String email,
    required String password,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/auth/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'role': role,
            'email': email,
            'password': password,
          }),
        )
        .timeout(timeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> ownerDashboard() async {
    final response = await http
        .get(Uri.parse('$baseUrl/dashboard/owner'))
        .timeout(timeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> students({int limit = 50}) async {
    final response = await http
        .get(Uri.parse('$baseUrl/students?limit=$limit'))
        .timeout(timeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> submitAttendance({
    required String studentId,
    required String status,
    String lesson = 'TYT Matematik',
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/attendance'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'studentId': studentId,
            'status': status,
            'lesson': lesson,
          }),
        )
        .timeout(timeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> parentNotifications() async {
    final response = await http
        .get(Uri.parse('$baseUrl/notifications?role=parent'))
        .timeout(timeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> createPayment({int amount = 8500}) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/payments/create'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'parentId': 'u-parent', 'amount': amount}),
        )
        .timeout(timeout);
    return _decode(response);
  }

  Future<Map<String, dynamic>> createReport() async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/reports/pdf'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'studentId': 'stu-001',
            'title': 'Haftalik gelisim raporu',
          }),
        )
        .timeout(timeout);
    return _decode(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    final Map<String, dynamic> body;
    try {
      final decoded = response.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body);
      body = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{'data': decoded};
    } catch (_) {
      throw CapApiException('Sunucudan gecersiz yanit alindi.');
    }

    if (response.statusCode >= 400) {
      throw CapApiException(
        body['message']?.toString() ?? 'API hatasi (${response.statusCode})',
      );
    }
    return body;
  }
}

class CapApiException implements Exception {
  CapApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
