import 'dart:convert';

import 'package:http/http.dart' as http;

class ModioException implements Exception {
  const ModioException(this.statusCode, this.message, {this.errorRef});
  final int statusCode;
  final String message;
  final int? errorRef;

  bool get isAuth => statusCode == 401;

  @override
  String toString() => 'ModioException($statusCode): $message';
}

class ModioClient {
  ModioClient({
    required this.httpClient,
    this.apiKey = defaultApiKey,
    this.accessToken,
    this.baseUrl = 'https://mod.io/v1',
    this.targetPlatform = 'windows',
  });

  static const defaultApiKey = '8a9094c7eb34ef2ae3db5b01565033df';
  static const gameId = 3809;
  static const gameRef = '@bonelab';

  final http.Client httpClient;
  final String apiKey;
  String? accessToken;
  final String baseUrl;
  final String targetPlatform;

  Map<String, String> get _headers {
    final h = <String, String>{'X-Modio-Platform': targetPlatform};
    final t = accessToken;
    if (t != null && t.isNotEmpty) {
      h['Cookie'] = 'Authorization=Bearer $t';
      h['Authorization'] = 'Bearer $t';
    }
    return h;
  }

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$baseUrl$path')
          .replace(queryParameters: {'api_key': apiKey, ...?query});

  Future<dynamic> get(String path, [Map<String, String>? query]) =>
      _send(() => httpClient.get(_uri(path, query), headers: _headers));

  Future<dynamic> post(String path, [Map<String, String>? body]) =>
      _send(() => httpClient.post(_uri(path), headers: _headers, body: body));

  Future<dynamic> put(String path, [Map<String, String>? body]) =>
      _send(() => httpClient.put(_uri(path), headers: _headers, body: body));

  Future<dynamic> delete(String path) =>
      _send(() => httpClient.delete(_uri(path), headers: _headers));

  Future<dynamic> _send(Future<http.Response> Function() send) async {
    final res = await send();
    dynamic body;
    try {
      body = jsonDecode(res.body);
    } on FormatException {
      body = null;
    }
    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    String message = res.reasonPhrase ?? 'HTTP ${res.statusCode}';
    int? ref;
    if (body is Map<String, dynamic>) {
      final e = body['error'];
      if (e is Map<String, dynamic>) {
        message = e['message'] as String? ?? message;
        ref = e['error_ref'] as int?;
      }
    }
    throw ModioException(res.statusCode, message, errorRef: ref);
  }
}
