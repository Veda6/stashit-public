// lib/services/global_auth_handler.dart
import 'package:smartsave/services/auth_service.dart';
import 'global_navigator.dart';
import '../routes/app_routes.dart';

class GlobalAuthHandler {
  /// Attempts to re-authenticate using AuthService.initAuth().
  /// Returns true if successful, false if user should be redirected to login.
  static Future<bool> handleAuthFailure() async {
    try {
      await AuthService.instance.initAuth();
      return true;
    } catch (_) {
      await AuthService.instance.logout();
      if (navigatorKey.currentState != null) {
        navigatorKey.currentState!.pushNamedAndRemoveUntil(
          AppRoutes.login,
          (route) => false,
        );
      }
      return false;
    }
  }
}
