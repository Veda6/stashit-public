import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:smartsave/services/auth_service.dart';

import 'auth_exception.dart';
import 'global_auth_handler.dart';

typedef RequestCallback = Future<http.Response> Function();

class ApiClient {
  // final String baseUrl = "https://stashit-service-274575480210.us-central1.run.app/api";
  final String baseUrl = "http://192.168.0.74:8080/api";
  final _storage = const FlutterSecureStorage();
  final http.Client _client;
  late AuthService _authService;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  void setAuthService(AuthService service) {
    _authService = service;
  }

  bool _isAuthEndpoint(String endpoint) => endpoint.startsWith('/auth/');

  Future<Map<String, String>> getAuthHeaders({bool isAuthenticated = false}) async {
    final headers = {'Content-Type': 'application/json; charset=UTF-8'};
    if (isAuthenticated) {
      var token = await _storage.read(key: 'auth_token');
      if (token == null) {
        try {
          await _authService.attemptRefresh();
          token = await _storage.read(key: 'auth_token');
          if (token == null) throw Exception('Session expired. Please log in again.');
        } catch (e) {
          // Don't throw here, let the request fail and be handled in _executeRequest
        }
      }
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future<http.Response> _executeRequest(
    String endpoint,
    bool isAuthenticated,
    RequestCallback makeRequest,
  ) async {
    var response = await makeRequest();
    if ((response.statusCode == 401 || response.statusCode == 403) && isAuthenticated && !_isAuthEndpoint(endpoint)) {
      // Try to refresh and retry the request
      final reauthSuccess = await GlobalAuthHandler.handleAuthFailure();
      if (reauthSuccess) {
        final headers = await getAuthHeaders(isAuthenticated: isAuthenticated);
        response = await makeRequest();
      } else {
        // User is redirected to login, do not throw error to UI
        // return response;
        throw AuthException();
      }
    }
    return response;
  }

  Future<http.Response> _request(
    String method,
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? params,
    bool isAuthenticated = true,
  }) async {
    var url = '$baseUrl$endpoint';
    if (params != null && params.isNotEmpty) {
      final query = Uri(queryParameters: params).query;
      url += '?$query';
    }
    final headers = await getAuthHeaders(isAuthenticated: isAuthenticated);
    final uri = Uri.parse(url);

    Future<http.Response> makeRequest() async {
      switch (method) {
        case 'GET':
          return _client.get(uri, headers: headers);
        case 'POST':
          return _client.post(
            uri,
            headers: headers,
            body: body is String ? body : (body != null ? jsonEncode(body) : null),
          );
        case 'PUT':
          return _client.put(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          );
        case 'DELETE':
          return _client.delete(uri, headers: headers);
        default:
          throw Exception('Unsupported HTTP method');
      }
    }

    return _executeRequest(endpoint, isAuthenticated, makeRequest);
  }

  Future<http.Response> post(
    String endpoint, {
    dynamic body,
    Map<String, dynamic>? params,
    bool isAuthenticated = false,
  }) =>
      _request('POST', endpoint, body: body, params: params, isAuthenticated: isAuthenticated);

  Future<http.Response> postWithParams(
    String endpoint, {
    required Map<String, dynamic> params,
    bool isAuthenticated = false,
  }) =>
      _request('POST', endpoint, params: params, isAuthenticated: isAuthenticated);

  Future<http.Response> get(
    String endpoint, {
    bool isAuthenticated = true,
  }) =>
      _request('GET', endpoint, isAuthenticated: isAuthenticated);

  Future<http.Response> put(
    String endpoint, {
    required Map<String, dynamic> body,
    bool isAuthenticated = true,
  }) =>
      _request('PUT', endpoint, body: body, isAuthenticated: isAuthenticated);

  Future<http.Response> delete(
    String endpoint, {
    bool isAuthenticated = true,
  }) =>
      _request('DELETE', endpoint, isAuthenticated: isAuthenticated);
}
