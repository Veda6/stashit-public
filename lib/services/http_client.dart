import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiClient {
  final String _baseUrl = "http://192.168.0.74:8080/api"; // Your local IP
  final _storage = const FlutterSecureStorage();
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, String>> _getHeaders({bool isAuthenticated = false}) async {
    final headers = {'Content-Type': 'application/json; charset=UTF-8'};
    if (isAuthenticated) {
      final token = await _storage.read(key: 'auth_token');
      if (token == null) {
        throw Exception('Attempted to make an authenticated request without a token.');
      }
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

// Add params to post method signature
  Future<http.Response> post(
    String endpoint, {
    dynamic? body, // Accepts Map<String, dynamic> or String
    Map<String, dynamic>? params,
    bool isAuthenticated = false,
  }) async {
    String url = '$_baseUrl$endpoint';
    if (params != null && params.isNotEmpty) {
      final query = Uri(queryParameters: params).query;
      url += '?$query';
    }
    return _client.post(
      Uri.parse(url),
      headers: await _getHeaders(isAuthenticated: isAuthenticated),
      body: body is String ? body : (body != null ? jsonEncode(body) : null),
    );
  }

  Future<http.Response> postWithParams(
    String endpoint, {
    required Map<String, dynamic> params,
    bool isAuthenticated = false,
  }) async {
    String url = '$_baseUrl$endpoint';
    if (params.isNotEmpty) {
      final query = Uri(queryParameters: params).query;
      url += '?$query';
    }
    return _client.post(
      Uri.parse(url),
      headers: await _getHeaders(isAuthenticated: isAuthenticated),
    );
  }

  Future<http.Response> get(String endpoint, {bool isAuthenticated = true}) async {
    return _client.get(
      Uri.parse('$_baseUrl$endpoint'),
      headers: await _getHeaders(isAuthenticated: isAuthenticated),
    );
  }

  Future<http.Response> put(String endpoint, {required Map<String, dynamic> body, bool isAuthenticated = true}) async {
    return _client.put(
      Uri.parse('$_baseUrl$endpoint'),
      headers: await _getHeaders(isAuthenticated: isAuthenticated),
      body: jsonEncode(body),
    );
  }

  Future<http.Response> delete(String endpoint, {bool isAuthenticated = true}) async {
    return _client.delete(
      Uri.parse('$_baseUrl$endpoint'),
      headers: await _getHeaders(isAuthenticated: isAuthenticated),
    );
  }
}
