import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartsave/presentation/splash_screen/splash_screen.dart';

import '../services/auth_service.dart';
import 'login/login_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);

    if (authService.isLoggedIn) {
      return const SplashScreen();
    } else {
      return const LoginScreen();
    }
  }
}
