import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:smartsave/services/auth_service.dart'; // IMPORT REMAINS

import 'global_navigator.dart';

typedef RequestCallback = Future<http.Response> Function();

class ApiClient {
  final String baseUrl = "http://192.168.0.118:8080/api";
  final _storage = const FlutterSecureStorage();
  final http.Client _client;

  late AuthService _authService;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  void setAuthService(AuthService service) {
    _authService = service;
  }

  bool _isAuthEndpoint(String endpoint) {
    return endpoint.startsWith('/auth/');
  }

  http.Response _checkResponse(http.Response response) {
    if (response.statusCode == 401 || response.statusCode == 403) {
      final requestUrl = response.request?.url.path ?? '';

      if (_isAuthEndpoint(requestUrl)) {
        GlobalAuthHandler.handleAuthFailure();
        throw Exception('Authentication Failed. Redirecting to login.');
      }
    }
    return response;
  }

  Future<Map<String, String>> getAuthHeaders() async {
    final token = await _storage.read(key: 'auth_token');
    if (token == null) {
      try {
        await _authService.attemptRefresh();
      } catch (e) {
        GlobalAuthHandler.handleAuthFailure();
        throw Exception('Session expired. Please log in again.');
      }
    }
    final authToken = await _storage.read(key: 'auth_token');
    if (authToken == null) {
      throw Exception('Session expired. Please log in again.');
    }
    return {
      'Authorization': 'Bearer $authToken',
      // Do NOT set Content-Type here; http.MultipartRequest sets it automatically
    };
  }

  Future<Map<String, String>> _getHeaders({bool isAuthenticated = false}) async {
    final headers = {'Content-Type': 'application/json; charset=UTF-8'}; // Fixed charset typo
    if (isAuthenticated) {
      final token = await _storage.read(key: 'auth_token');
      if (token == null) {
        try {
          await _authService.attemptRefresh();
          final newToken = await _storage.read(key: 'auth_token');
          if (newToken == null) {
            throw Exception('Session expired. Please log in again.');
          }
        } catch (e) {
          GlobalAuthHandler.handleAuthFailure();
          throw Exception('Session expired. Please log in again.');
        }
      }
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<http.Response> _executeRequest(
    String endpoint,
    bool isAuthenticated,
    RequestCallback makeRequest, // The function that makes the actual http call
  ) async {
    var response = await makeRequest();
    if (response.statusCode == 401 && isAuthenticated && !_isAuthEndpoint(endpoint)) {
      try {
        await _authService.attemptRefresh();
        response = await makeRequest();
      } catch (e) {
        GlobalAuthHandler.handleAuthFailure();
        throw Exception('Session expired. Please log in again.');
      }
    }
    return _checkResponse(response);
  }

  Future<http.Response> post(
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? params,
    bool isAuthenticated = false,
  }) async {
    String url = '$baseUrl$endpoint';
    if (params != null && params.isNotEmpty) {
      final query = Uri(queryParameters: params).query;
      url += '?$query';
    }
    final requestBody = body is String ? body : (body != null ? jsonEncode(body) : null);
    Future<http.Response> makeRequest() async {
      final headers = await _getHeaders(isAuthenticated: isAuthenticated);
      return _client.post(
        Uri.parse(url),
        headers: headers,
        body: requestBody,
      );
    }

    return _executeRequest(endpoint, isAuthenticated, makeRequest);
  }

  Future<http.Response> postWithParams(
    String endpoint, {
    required Map<String, dynamic> params,
    bool isAuthenticated = false,
  }) async {
    String url = '$baseUrl$endpoint';
    if (params.isNotEmpty) {
      final query = Uri(queryParameters: params).query;
      url += '?$query';
    }

    // Specific logic for this POST (no body)
    Future<http.Response> makeRequest() async {
      final headers = await _getHeaders(isAuthenticated: isAuthenticated);
      return _client.post(
        Uri.parse(url),
        headers: headers,
      );
    }

    return _executeRequest(endpoint, isAuthenticated, makeRequest);
  }

  Future<http.Response> get(String endpoint, {bool isAuthenticated = true}) async {
    final url = Uri.parse('$baseUrl$endpoint');

    // Specific logic for GET
    Future<http.Response> makeRequest() async {
      final headers = await _getHeaders(isAuthenticated: isAuthenticated);
      return _client.get(
        url,
        headers: headers,
      );
    }

    return _executeRequest(endpoint, isAuthenticated, makeRequest);
  }

  Future<http.Response> put(String endpoint, {required Map<String, dynamic> body, bool isAuthenticated = true}) async {
    final url = Uri.parse('$baseUrl$endpoint');
    final requestBody = jsonEncode(body);

    // Specific logic for PUT
    Future<http.Response> makeRequest() async {
      final headers = await _getHeaders(isAuthenticated: isAuthenticated);
      return _client.put(
        url,
        headers: headers,
        body: requestBody,
      );
    }

    return _executeRequest(endpoint, isAuthenticated, makeRequest);
  }

  Future<http.Response> delete(String endpoint, {bool isAuthenticated = true}) async {
    final url = Uri.parse('$baseUrl$endpoint');

    // Specific logic for DELETE
    Future<http.Response> makeRequest() async {
      final headers = await _getHeaders(isAuthenticated: isAuthenticated);
      return _client.delete(
        url,
        headers: headers,
      );
    }

    return _executeRequest(endpoint, isAuthenticated, makeRequest);
  }
}
