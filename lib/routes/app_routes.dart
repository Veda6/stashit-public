// lib/routes/app_routes.dart
import 'package:flutter/material.dart';

import '../models/media_content.dart';
import '../presentation/ai_planner/ai_planner_chat.dart';
import '../presentation/content_categories/content_categories.dart';
import '../presentation/content_detail_view/content_detail_view.dart';
import '../presentation/explore_map/explore_map.dart';
import '../presentation/favorites_feed/favorites_feed.dart';
import '../presentation/home_feed/home_feed.dart';
import '../presentation/login/login_screen.dart';
import '../presentation/onboarding_flow/onboarding_flow.dart';
import '../presentation/profile_and_settings/profile_and_settings.dart';
import '../presentation/reels_feed/reels_feed.dart';
import '../presentation/register/register_screen.dart';
import '../presentation/search_and_filter/search_and_filter.dart';
import '../presentation/share_extension_interface/share_extension_interface.dart';
import '../presentation/smart_notifications_settings/smart_notifications_settings.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/auth_wrapper.dart';

class AppRoutes {
  static const String initial = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String contentDetailView = '/content-detail-view';
  static const String smartNotificationsSettings = '/smart-notifications-settings';
  static const String splash = '/splash-screen';
  static const String shareExtensionInterface = '/share-extension-interface';
  static const String searchAndFilter = '/search-and-filter';
  static const String homeFeed = '/home-feed';
  static const String onboardingFlow = '/onboarding-flow';
  static const String profileAndSettings = '/profile-and-settings';
  static const String contentCategories = '/content-categories';
  static const String authWrapper = '/auth-wrapper';
  static const String favorites = '/favorites';
  static const String exploreMap = '/explore-map';
  static const String reels = '/reels';
  static const String aiPlanner = '/ai-planner';

  // Register all routes here
  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    smartNotificationsSettings: (context) => const SmartNotificationsSettings(),
    splash: (context) => const SplashScreen(),
    contentDetailView: (context) {
      final content = ModalRoute.of(context)?.settings.arguments as MediaContent?;
      // Fallback for missing content
      if (content == null) {
        return Scaffold(
          appBar: AppBar(title: const Text("Error")),
          body: const Center(child: Text("Content not found.")),
        );
      }
      return ContentDetailView(content: content);
    },
    shareExtensionInterface: (context) {
      final args = ModalRoute.of(context)?.settings.arguments;
      String? url;
      String? filePath;
      if (args is Map) {
        url = args["url"] as String?;
        filePath = args["filePath"] as String?;
      } else if (args is String) {
        url = args;
      }
      return ShareExtensionInterface(
        initialUrl: url,
        initialFilePath: filePath,
      );
    },
    forgotPassword: (context) {
      // TODO: Build the ForgotPasswordScreen widget
      return Scaffold(
        appBar: AppBar(title: const Text("Forgot Password")),
        body: const Center(child: Text("Forgot Password Screen Placeholder")),
      );
    },
    authWrapper: (context) => AuthWrapper(),
    searchAndFilter: (context) => const SearchAndFilter(),
    homeFeed: (context) => const HomeFeed(),
    onboardingFlow: (context) => const OnboardingFlow(),
    profileAndSettings: (context) => const ProfileAndSettings(),
    contentCategories: (context) => const ContentCategories(),
    login: (context) => const LoginScreen(),
    register: (context) => const RegisterScreen(),
    favorites: (context) => const FavoritesFeed(),
    exploreMap: (context) => const ExploreMap(),
    reels: (context) => const ReelsFeed(),
    aiPlanner: (context) => const AIPlannerChat(),
  };
}
