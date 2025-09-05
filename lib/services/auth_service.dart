import 'package:flutter/material.dart';
import 'api_service.dart';

class AuthService with ChangeNotifier {
  final ApiService _apiService = ApiService();
  bool _isLoggedIn = false;

  bool get isLoggedIn => _isLoggedIn;

  Future<bool> register(String username, String email, String password) async {
    final success = await _apiService.register(username, email, password);
    if (success) {
      _isLoggedIn = true;
      notifyListeners();
    }
    return success;
  }

  Future<void> initAuth() async {
    _isLoggedIn = await _apiService.isAuthenticated();
    notifyListeners();
  }

  Future<bool> login(String usernameOrEmail, String password) async {
    final success = await _apiService.login(usernameOrEmail, password);
    if (success) {
      _isLoggedIn = true;
      notifyListeners();
    }
    return success;
  }

  Future<void> signOut() async {
    await _apiService.signOut();
    _isLoggedIn = false;
    notifyListeners();
  }
}
