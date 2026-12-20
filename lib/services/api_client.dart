import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Error with a message that can be shown to the user.
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

/// Sends requests to one resource of the WildFly REST API (projetWildfly).
class ApiClient {
  static const _timeout = Duration(seconds: 10);
  static const _headers = {'Content-Type': 'application/json'};

  // Optional: flutter run --dart-define=API_HOST=http://192.168.1.10:8080
  static const _customHost = String.fromEnvironment('API_HOST');

  static String get _host {
    if (_customHost.isNotEmpty) return _customHost;
    // Web: same address as the page, forwarded by web_dev_config.yaml
    if (kIsWeb) return Uri.base.origin;
    // Android emulator: 10.0.2.2 is the computer's localhost
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  final String resource; // for example 'students'
  final Map<int, String> errorMessages; // message for each HTTP status
  final http.Client _client = http.Client();

  ApiClient(this.resource, {required this.errorMessages});

  void close() => _client.close();

  Uri _uri(String path) =>
      Uri.parse('$_host/projetWildfly/api/$resource$path');

  Future<dynamic> get([String path = '']) => _send(_client.get(_uri(path)));

  Future<dynamic> post(Map<String, dynamic> body) =>
      _send(_client.post(_uri(''), headers: _headers, body: jsonEncode(body)));

  Future<dynamic> put(int id, Map<String, dynamic> body) => _send(
      _client.put(_uri('/$id'), headers: _headers, body: jsonEncode(body)));

  Future<dynamic> delete(int id) => _send(_client.delete(_uri('/$id')));

  /// Returns the decoded JSON, or throws an [ApiException].
  Future<dynamic> _send(Future<http.Response> request) async {
    final http.Response response;
    try {
      response = await request.timeout(_timeout);
    } catch (e) {
      debugPrint('$e');
      throw const ApiException(
          'Serveur inaccessible. Vérifiez que WildFly est démarré.');
    }

    final status = response.statusCode;
    if (status < 200 || status >= 300) {
      throw ApiException(errorMessages[status] ?? 'Erreur du serveur ($status)');
    }
    if (response.bodyBytes.isEmpty) return null; // DELETE returns 204
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ApiException('Réponse du serveur invalide');
    }
  }
}
