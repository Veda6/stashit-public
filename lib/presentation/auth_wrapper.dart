import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartsave/presentation/home_feed/home_feed.dart';
import 'package:smartsave/presentation/login/login_screen.dart';
import 'package:smartsave/services/auth_service.dart';

class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, child) {
        if (authService.isInitializing) {
          // While initializing, show a loading screen.
          // This prevents the "flash" to the login screen.
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // 2. ONLY after initializing, check the logged-in status.
        return authService.isLoggedIn ? const HomeFeed() : const LoginScreen();
      },
    );
  }
}
