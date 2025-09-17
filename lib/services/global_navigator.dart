import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smartsave/services/auth_service.dart';
import '../routes/app_routes.dart';

/// A global key to access the Navigator state from anywhere in the app.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

/// This class provides a static method to handle global auth failures.
/// It uses the global navigatorKey to safely get the app's BuildContext,
/// finds the AuthService via Provider, and triggers a global logout.
class GlobalAuthHandler {
  static void handleAuthFailure() {
    // Get the current context (if available) from the navigator key.
    final BuildContext? context = navigatorKey.currentState?.context;

    if (context != null) {
      // Use the context to find the AuthService from the Provider tree.
      // listen: false is crucial as this is a one-time action, not a listener.
      final authService = Provider.of<AuthService>(context, listen: false);

      // Perform the logout logic from your AuthService.
      authService.logout().then((_) {
        // After logout is confirmed, force navigate to the login screen
        // and remove all other routes from the stack, so the user cannot press "back".
        navigatorKey.currentState?.pushNamedAndRemoveUntil(
          AppRoutes.login,
          (Route<dynamic> route) => false, // This predicate removes all routes.
        );
      });
    }
  }
}
