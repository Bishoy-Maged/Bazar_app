import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final int? statusCode;
  final String message;
  final Object? details;

  ApiException(this.message, {this.statusCode, this.details});

  @override
  String toString() => 'ApiException(statusCode: $statusCode, message: $message)';
}

class ApiClient {
  ApiClient({
    required this.baseUrl,
    http.Client? httpClient,
  }) : _http = httpClient ?? http.Client();

  final String baseUrl;
  final http.Client _http;

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? headers,
  }) async {
    final res = await _http.get(_uri(path), headers: headers);
    return _decodeJson(res);
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, String>? headers,
    Object? body,
  }) async {
    final res = await _http.post(
      _uri(path),
      headers: {
        'Content-Type': 'application/json',
        ...?headers,
      },
      body: body == null ? null : jsonEncode(body),
    );
    return _decodeJson(res);
  }

  Map<String, dynamic> _decodeJson(http.Response res) {
    final status = res.statusCode;
    final isOk = status >= 200 && status < 300;

    Object? decoded;
    try {
      decoded = res.body.isEmpty ? null : jsonDecode(res.body);
    } catch (_) {
      decoded = res.body;
    }

    if (!isOk) {
      String msg = 'Request failed';
      if (decoded is Map<String, dynamic>) {
        msg = (decoded['message']?.toString().isNotEmpty ?? false)
            ? decoded['message'].toString()
            : msg;
      }
      throw ApiException(msg, statusCode: status, details: decoded);
    }

    if (decoded is Map<String, dynamic>) return decoded;
    throw ApiException(
      'Unexpected response format',
      statusCode: status,
      details: decoded,
    );
  }
}

