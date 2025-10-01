import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartsave/presentation/home_feed/home_feed.dart';
import 'package:smartsave/presentation/login/login_screen.dart';
import 'package:smartsave/presentation/register/register_screen.dart';
import 'package:smartsave/services/auth_service.dart';

import '../routes/app_routes.dart';

class AuthWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, child) {
        if (authService.isInitializing) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final currentRoute = ModalRoute.of(context)?.settings.name;
        if (!authService.isLoggedIn) {
          if (currentRoute == AppRoutes.register) {
            return const RegisterScreen();
          }
          return const LoginScreen();
        }

        // If logged in, go to home
        return const HomeFeed();
      },
    );
  }
}
