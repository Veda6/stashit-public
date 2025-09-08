import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartsave/presentation/home_feed/home_feed.dart';
import 'package:smartsave/presentation/login/login_screen.dart';
import 'package:smartsave/services/auth_service.dart';

class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Listens to changes in the AuthService
    return Consumer<AuthService>(
      builder: (context, authService, child) {
        // Shows HomeFeed if logged in, otherwise shows LoginScreen
        return authService.isLoggedIn ? HomeFeed() : LoginScreen();
      },
    );
  }
}
