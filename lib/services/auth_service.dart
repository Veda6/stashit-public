import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:smartsave/models/auth_response.dart';
import 'package:smartsave/services/http_client.dart';

class AuthService with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  final _storage = const FlutterSecureStorage();

  bool _isLoggedIn = false;
  String? _token;

  bool get isLoggedIn => _isLoggedIn;

  Future<void> initAuth() async {
    _token = await _storage.read(key: 'auth_token');
    _isLoggedIn = _token != null;
    notifyListeners();
  }

  // This method is now only used internally for convenience
  Future<String?> getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  Future<void> login(String email, String password) async {
    try {
      final response = await _apiClient.post(
        '/auth/login',
        body: {'usernameOrEmail': email, 'password': password},
        isAuthenticated: false,
      );
      print('Login response: ${response.statusCode} ${response.body}');
      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(jsonDecode(response.body));
        _token = authResponse.accessToken;
        await _storage.write(key: 'auth_token', value: _token);
        await _storage.write(
            key: 'refresh_token', value: authResponse.refreshToken);
        _isLoggedIn = true;
        notifyListeners();
      } else {
        throw Exception('Failed to login: ${response.body}');
      }
    } catch (e) {
      print('Login failed: $e');
      rethrow;
    }
  }

  Future<void> register(String username, String email, String password) async {
    try {
      final response = await _apiClient.post(
        '/auth/register',
        body: {'username': username, 'email': email, 'password': password},
        isAuthenticated: false, // This is an unauthenticated call
      );

      if (response.statusCode == 200) {
        await login(email, password);
      } else {
        throw Exception('Failed to register: ${response.body}');
      }
    } catch (e) {
      print('Registration failed: $e');
      rethrow;
    }
  }

  Future<void> logout() async {
    _token = null;
    await _storage.delete(key: 'auth_token');
    await _storage.delete(key: 'refresh_token');
    _isLoggedIn = false;
    notifyListeners();
  }
}
