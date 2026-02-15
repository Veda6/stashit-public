import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:saveitai/presentation/home_feed/home_feed.dart';
import 'package:saveitai/presentation/login/login_screen.dart';
import 'package:saveitai/presentation/register/register_screen.dart';
import 'package:saveitai/services/auth_service.dart';
import 'package:saveitai/services/notification_service.dart';
import 'package:saveitai/services/location_service.dart';

import '../routes/app_routes.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _servicesInitialized = false;

  /// Initialize both notifications and location services
  Future<void> _initializeServices() async {
    if (_servicesInitialized) return;
    _servicesInitialized = true;
    await NotificationService().initNotifications();
    await LocationService().startLocationUpdates();
  }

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
          _servicesInitialized = false; // Reset when logged out
          if (currentRoute == AppRoutes.register) {
            return const RegisterScreen();
          }
          return const LoginScreen();
        }

        // If logged in, initialize services and go to home
        _initializeServices();
        return const HomeFeed();
      },
    );
  }
}
