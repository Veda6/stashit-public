import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  final String _baseUrl =
      dotenv.env['API_BASE_URL'] ?? "http://192.168.0.74:8080/api";
  final _storage = const FlutterSecureStorage();

  // A simple flag to prevent multiple token refresh requests at the same time.
  bool _isRefreshing = false;

  Future<Map<String, String>?> _getTokens() async {
    final accessToken = await _storage.read(key: 'accessToken');
    final refreshToken = await _storage.read(key: 'refreshToken');
    if (accessToken != null && refreshToken != null) {
      return {'accessToken': accessToken, 'refreshToken': refreshToken};
    }
    return null;
  }

  Future<void> _storeTokens(Map<String, String> tokens) async {
    await _storage.write(key: 'accessToken', value: tokens['accessToken']);
    await _storage.write(key: 'refreshToken', value: tokens['refreshToken']);
  }

  Future<bool> isAuthenticated() async {
    final token = await _storage.read(key: 'accessToken');
    return token != null && token.isNotEmpty;
  }

  Future<http.Response> _makeAuthenticatedRequest(
    Future<http.Response> Function(Map<String, String>) requestFunction,
  ) async {
    final tokens = await _getTokens();
    if (tokens == null) {
      throw Exception('Not authenticated');
    }

    final headers = {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${tokens['accessToken']}'
    };

    var response = await requestFunction(headers);

    if (response.statusCode == 401 && !_isRefreshing) {
      _isRefreshing = true;
      final newTokens = await _refreshToken(tokens['refreshToken']!);
      if (newTokens != null) {
        await _storeTokens(newTokens);
        // Retry the original request with the new token
        final newHeaders = {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${newTokens['accessToken']}'
        };
        response = await requestFunction(newHeaders);
      }
      _isRefreshing = false;
    }

    return response;
  }

  Future<Map<String, String>?> _refreshToken(String refreshToken) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/refresh'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'refreshToken': refreshToken}),
    );

    if (response.statusCode == 200) {
      return Map<String, String>.from(jsonDecode(response.body));
    }
    return null;
  }

  //
  // AUTHENTICATION METHODS
  //

  Future<bool> register(String username, String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(
          {'username': username, 'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final tokens = Map<String, String>.from(jsonDecode(response.body));
      await _storeTokens(tokens);
      return true;
    }
    return false;
  }

  Future<bool> postFcmToken(fcmToken) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/user/fcm-token'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'token': fcmToken}),
    );

    if (response.statusCode == 200) {
      return true;
    }
    return false;
  }

  Future<bool> login(String usernameOrEmail, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(
          {'usernameOrEmail': usernameOrEmail, 'password': password}),
    );

    if (response.statusCode == 200) {
      final tokens = Map<String, String>.from(jsonDecode(response.body));
      await _storeTokens(tokens);
      return true;
    }
    return false;
  }

  Future<void> signOut() async {
    await _makeAuthenticatedRequest((headers) async {
      final response = await http.post(
        Uri.parse('$_baseUrl/user/sign-out'),
        headers: headers,
      );
      return response;
    });
    await _storage.deleteAll();
  }

  //
  // Example Authenticated Request
  //

  Future<Map<String, dynamic>> getMe() async {
    final response = await _makeAuthenticatedRequest((headers) async {
      return await http.get(
        Uri.parse('$_baseUrl/user/me'),
        headers: headers,
      );
    });

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get user data');
    }
  }
}
