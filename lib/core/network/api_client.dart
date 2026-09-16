import 'dart:convert';
import 'dart:io';

class ApiClient {
  final String baseUrl;
  final HttpClient _client;

  ApiClient({required this.baseUrl}) : _client = HttpClient() {
    _client.connectionTimeout = const Duration(seconds: 30);
  }

  Future<Map<String, dynamic>> get(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    final request = await _client.getUrl(uri);
    request.headers.set('Content-Type', 'application/json');
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(body) as Map<String, dynamic>;
    }
    throw HttpException('Request failed with status ${response.statusCode}: $body');
  }

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> data) async {
    final uri = Uri.parse('$baseUrl$path');
    final request = await _client.postUrl(uri);
    request.headers.set('Content-Type', 'application/json');
    request.add(utf8.encode(json.encode(data)));
    final response = await request.close();
    final body = await response.transform(utf8.decoder).join();
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return json.decode(body) as Map<String, dynamic>;
    }
    throw HttpException('Request failed with status ${response.statusCode}: $body');
  }

  void dispose() {
    _client.close();
  }
}
