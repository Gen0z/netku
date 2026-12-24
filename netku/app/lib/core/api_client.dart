import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Satu-satunya kelas yang berurusan dengan HTTP.
class ApiClient {
  ApiClient({required this.baseUrl, http.Client? client})
      : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;
  String? token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      };

  Future<dynamic> get(String path) =>
      _send(() => _client.get(Uri.parse('$baseUrl$path'), headers: _headers));

  Future<dynamic> post(String path, Map<String, dynamic> body) =>
      _send(() => _client.post(Uri.parse('$baseUrl$path'),
          headers: _headers, body: jsonEncode(body)));

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final res = await request().timeout(const Duration(seconds: 10));
      final data = jsonDecode(res.body);
      if (res.statusCode >= 400) {
        throw ApiException(
          data is Map ? '${data['error']}' : 'Permintaan gagal',
          statusCode: res.statusCode,
        );
      }
      return data;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Server terlalu lama merespons');
    } on FormatException {
      throw ApiException('Respons server tidak valid');
    } on http.ClientException {
      throw ApiException('Tidak bisa terhubung ke server');
    }
  }
}
