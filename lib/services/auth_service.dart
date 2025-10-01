// lib/services/auth_service.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:smartsave/models/auth_response.dart';
import 'package:smartsave/services/http_client.dart';
import '../routes/app_routes.dart';
import 'api_service.dart';
import 'notification_service.dart';
// --- Add this import for navigation ---
import 'global_navigator.dart';

class AuthService with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();
  final _storage = const FlutterSecureStorage();
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final NotificationService _notificationService = NotificationService();

  bool _isInitializing = true;
  bool get isInitializing => _isInitializing;

  bool _isLoggedIn = false;
  String? _token; // This is the Access Token

  bool get isLoggedIn => _isLoggedIn;

  // --- Add static instance for global access ---
  static AuthService? _instance;
  static AuthService get instance => _instance!;
  AuthService() {
    _apiClient.setAuthService(this);
    _instance = this;
  }

  Future<void> googleSignIn() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken == null) {
        throw Exception("Failed to get Google ID Token.");
      }

      final response = await _apiClient.post(
        '/auth/google',
        body: {'token': idToken},
        isAuthenticated: false,
      );

      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(jsonDecode(response.body));
        await _saveTokensAndUpdateState(authResponse);
        notifyListeners();
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Google Sign-In Failed');
      }
    } catch (e) {
      print("Google Sign-In Error: $e");
      await _googleSignIn.signOut();
      throw Exception('Failed to sign in with Google.');
    }
  }

  Future<void> _saveTokensAndUpdateState(AuthResponse authResponse) async {
    _token = authResponse.accessToken;
    await _storage.write(key: 'auth_token', value: _token);
    await _storage.write(key: 'refresh_token', value: authResponse.refreshToken);
    _isLoggedIn = true;
    await _notificationService.registerDeviceToken();
  }

  Future<void> attemptRefresh() async {
    final String? refreshToken = await _storage.read(key: 'refresh_token');
    if (refreshToken == null) {
      throw Exception('No refresh token available.');
    }

    final client = http.Client();
    try {
      final response = await client.post(
        Uri.parse('${_apiClient.baseUrl}/auth/refresh'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'token': refreshToken}),
      );

      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(jsonDecode(response.body));
        await _saveTokensAndUpdateState(authResponse);
      } else {
        throw Exception('Refresh token failed');
      }
    } finally {
      client.close();
    }
  }

  Future<void> googleRegister() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        return;
      }
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final String? idToken = googleAuth.idToken;
      if (idToken == null) {
        throw Exception("Failed to get Google ID Token.");
      }
      final response = await _apiClient.post(
        '/auth/google-register',
        body: {'token': idToken},
        isAuthenticated: false,
      );
      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(jsonDecode(response.body));
        await _saveTokensAndUpdateState(authResponse);
        notifyListeners();
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['message'] ?? 'Google Registration Failed');
      }
    } catch (e) {
      print("Google Registration Error: $e");
      await _googleSignIn.signOut();
      throw Exception('Failed to register with Google.');
    }
  }

  // --- Registration logic (remove country, state, pincode, suburb) ---
  Future<void> register(
    String username,
    String email,
    String password, {
    required String firstName,
    required String lastName,
  }) async {
    final body = {
      'username': username,
      'email': email,
      'password': password,
      'firstName': firstName,
      'lastName': lastName,
    };

    final response = await _apiClient.post(
      '/auth/register',
      body: body,
      isAuthenticated: false,
    );

    if (response.statusCode != 200) {
      throw Exception('Registration failed: ${response.body}');
    }
    // Registration successful, set tokens if returned
    if (response.body.isNotEmpty) {
      final authResponse = AuthResponse.fromJson(jsonDecode(response.body));
      await _saveTokensAndUpdateState(authResponse);
      notifyListeners();
    }
  }

  Future<void> initAuth() async {
    try {
      // This will set _isLoggedIn = true internally if it succeeds
      await attemptRefresh();
      await _notificationService.registerDeviceToken();
    } catch (e) {
      // This will set _isLoggedIn = false internally
      await deleteTokens();
      rethrow;
    } finally {
      // This one notification tells the AuthWrapper the FINAL result
      // of the initialization attempt. This logic is correct and unchanged.
      _isInitializing = false;
      notifyListeners();
    }
  }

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
        await _saveTokensAndUpdateState(AuthResponse.fromJson(jsonDecode(response.body)));
        notifyListeners();
        if (navigatorKey.currentState != null) {
          navigatorKey.currentState!.pushNamedAndRemoveUntil(
            AppRoutes.homeFeed, // Replace with your actual home route
            (route) => false,
          );
        }
      } else {
        throw Exception('Failed to login: ${response.body}');
      }
    } catch (e) {
      print('Login failed: $e');
      rethrow;
    }
  }

  Future<bool> validateToken(String authToken) async {
    try {
      final response = await _apiClient.post(
        '/auth/validate',
        body: {'authToken': authToken},
        isAuthenticated: false,
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Token validation request failed: $e");
      return false;
    }
  }

  Future<void> deleteTokens() async {
    _token = null;
    _isLoggedIn = false;
    await _storage.delete(key: 'auth_token');
    await _storage.delete(key: 'refresh_token');
  }

  Future<void> logout() async {
    await deleteTokens();
    await _googleSignIn.signOut();
    notifyListeners(); // This was already correct.
  }
}
