import 'package:flutter/material.dart';

import '../presentation/content_categories/content_categories.dart';
import '../presentation/content_detail_view/content_detail_view.dart';
import '../presentation/home_feed/home_feed.dart';
import '../presentation/login/login_screen.dart';
import '../presentation/onboarding_flow/onboarding_flow.dart';
import '../presentation/profile_and_settings/profile_and_settings.dart';
import '../presentation/register/register_screen.dart';
import '../presentation/search_and_filter/search_and_filter.dart';
import '../presentation/share_extension_interface/share_extension_interface.dart';
import '../presentation/smart_notifications_settings/smart_notifications_settings.dart';
import '../presentation/splash_screen/splash_screen.dart';

class AppRoutes {
  static const String initial = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String contentDetailView = '/content-detail-view';
  static const String smartNotificationsSettings =
      '/smart-notifications-settings';
  static const String splash = '/splash-screen';
  static const String shareExtensionInterface = '/share-extension-interface';
  static const String searchAndFilter = '/search-and-filter';
  static const String homeFeed = '/home-feed';
  static const String onboardingFlow = '/onboarding-flow';
  static const String profileAndSettings = '/profile-and-settings';
  static const String contentCategories = '/content-categories';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(), // Start with the splash screen
    contentDetailView: (context) => const ContentDetailView(),
    smartNotificationsSettings: (context) => const SmartNotificationsSettings(),
    splash: (context) => const SplashScreen(),
    shareExtensionInterface: (context) => const ShareExtensionInterface(),
    searchAndFilter: (context) => const SearchAndFilter(),
    homeFeed: (context) => const HomeFeed(),
    onboardingFlow: (context) => const OnboardingFlow(),
    profileAndSettings: (context) => const ProfileAndSettings(),
    contentCategories: (context) => const ContentCategories(),
    login: (context) => const LoginScreen(),
    register: (context) => const RegisterScreen(),
  };
}
