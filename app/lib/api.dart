import 'dart:convert';

import 'package:http/http.dart' as http;

import 'l10n.dart';
import 'config.dart';

class ApiException implements Exception {
  final String message;
  final bool unauthorized;
  ApiException(this.message, {this.unauthorized = false});

  @override
  String toString() => message;
}

class Api {
  String? token;

  Future<dynamic> get(String path) => _send('GET', path);
  Future<dynamic> post(String path, [Map<String, dynamic>? body]) =>
      _send('POST', path, body);
  Future<dynamic> patch(String path, Map<String, dynamic> body) =>
      _send('PATCH', path, body);
  Future<dynamic> delete(String path) => _send('DELETE', path);

  Future<dynamic> _send(String method, String path,
      [Map<String, dynamic>? body]) async {
    final request = http.Request(method, Uri.parse('$apiBaseUrl/api$path'));
    request.headers['Content-Type'] = 'application/json';
    request.headers['Accept'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Token $token';
    if (body != null) request.body = jsonEncode(body);

    final http.Response response;
    try {
      final streamed = await request.send().timeout(const Duration(seconds: 120));
      response = await http.Response.fromStream(streamed);
    } on Exception {
      throw ApiException(tr('Нет связи с сервером. Проверьте интернет'));
    }

    dynamic data;
    try {
      final text = utf8.decode(response.bodyBytes);
      data = text.isEmpty ? null : jsonDecode(text);
    } on FormatException {
      data = null;
    }

    final code = response.statusCode;
    if (code >= 200 && code < 300) return data;
    if (code == 401 && token != null) {
      throw ApiException(tr('Войдите заново'), unauthorized: true);
    }
    final text = data is Map ? (data['error'] ?? data['detail']) : null;
    throw ApiException(text != null
        ? tr(text.toString())
        : trf('Ошибка сервера ({code})', {'code': code}));
  }
}
