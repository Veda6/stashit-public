import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart'; // Import for kDebugMode
import 'package:saveitai/services/in_app_notification_service.dart';
import '../models/media_content_summary_dto.dart';
import '../routes/app_routes.dart';
import 'api_service.dart';
import 'global_navigator.dart';

class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final ApiService _apiService = ApiService();
  final InAppNotificationService _inAppNotificationService = InAppNotificationService.instance;

  Future<void> initNotifications() async {
    await _firebaseMessaging.requestPermission();

    // Handles messages when the app is in the foreground.
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('Got a message whilst in the foreground!');
        print('Message data: ${message.data}');
      }
      if (message.notification != null) {
        if (kDebugMode) {
          print('Message also contained a notification: ${message.notification?.title}');
        }
        // Show in-app notification banner
        _showInAppNotification(message);
      }
    });

    // CHANGE: Added logic to handle notification taps that open the app from the background.
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('A new onMessageOpenedApp event was published!');
      }
      _handleNotificationNavigation(message.data);
    });

    // CHANGE: Added logic to handle the initial message that opened the app from a terminated state.
    _firebaseMessaging.getInitialMessage().then((RemoteMessage? message) {
      if (message != null) {
        if (kDebugMode) {
          print('App opened from terminated state by a notification!');
        }
        _handleNotificationNavigation(message.data);
      }
    });

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  /// Show an in-app notification banner when a message is received in foreground
  void _showInAppNotification(RemoteMessage message) {
    final notification = message.notification;
    final data = message.data;

    if (notification == null) return;

    final bool isContentNotification = _isContentNotification(data);
    final String? mediaContentId = isContentNotification ? _extractFirstMediaContentId(data) : null;

    _inAppNotificationService.showNotification(
      title: notification.title ?? 'New Notification',
      message: notification.body ?? '',
      actionText: isContentNotification && mediaContentId != null ? 'View Now' : 'Go to Home',
      mediaContentId: mediaContentId,
      onAction: () async {
        _inAppNotificationService.dismiss();
        if (isContentNotification && mediaContentId != null) {
          await _navigateToContent(mediaContentId);
        } else {
          // Navigate to home feed for non-content notifications
          navigatorKey.currentState?.pushNamedAndRemoveUntil(
            AppRoutes.homeFeed,
            (route) => false,
          );
        }
      },
    );
  }

  /// Extract the first media content ID from notification data
  /// Data structure: { "NEW_CONTENT_SUCCESS": "[{id, title, imageUrl}, ...]", ... }
  /// or { "CONTENT_RECOMMENDATION": "[{id, title, imageUrl}, ...]", ... }
  /// Returns null if no valid MediaContentSummaryDTO list is found
  String? _extractFirstMediaContentId(Map<String, dynamic> data) {
    // Check for content notification type keys
    final contentNotificationTypes = [
      NotificationType.NEW_CONTENT_SUCCESS.name,
      NotificationType.CONTENT_RECOMMENDATION.name,
    ];

    for (final key in contentNotificationTypes) {
      if (data.containsKey(key)) {
        try {
          final jsonString = data[key] as String;
          final List<dynamic> contentList = jsonDecode(jsonString);
          if (contentList.isNotEmpty) {
            final firstContent = MediaContentSummaryDTO.fromJson(
              contentList[0] as Map<String, dynamic>,
            );
            return firstContent.id;
          }
        } catch (e) {
          if (kDebugMode) {
            print('Failed to parse content for $key: $e');
          }
        }
      }
    }

    return null;
  }

  /// Check if this notification should navigate to content details
  /// Only NEW_CONTENT_SUCCESS and CONTENT_RECOMMENDATION should navigate to content
  bool _isContentNotification(Map<String, dynamic> data) {
    return data.containsKey(NotificationType.NEW_CONTENT_SUCCESS.name) || data.containsKey(NotificationType.CONTENT_RECOMMENDATION.name);
  }

  /// Navigate to a specific media content by ID
  /// Fetches the full MediaContent from the backend first, then navigates
  Future<void> _navigateToContent(String mediaContentId) async {
    if (kDebugMode) {
      print('Navigating to content with ID: $mediaContentId');
    }

    try {
      // Fetch the full MediaContent from the backend
      final mediaContent = await _apiService.getMediaContentById(mediaContentId);

      // Navigate using the same pattern as Homepage
      final navigator = navigatorKey.currentState;
      if (navigator != null) {
        navigator.pushNamed(
          AppRoutes.contentDetailView,
          arguments: mediaContent,
        );
      } else {
        if (kDebugMode) {
          print('Navigator not available, cannot navigate to content');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to fetch media content: $e');
      }
      // Fallback to home feed on error
      _navigateToHomeFeed();
    }
  }

  /// Navigate to home feed
  void _navigateToHomeFeed() {
    if (kDebugMode) {
      print('Navigating to home feed');
    }
    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      AppRoutes.homeFeed,
      (route) => false,
    );
  }

  // Handle navigation from background/terminated notification tap
  // Navigates to content details for NEW_CONTENT_SUCCESS and CONTENT_RECOMMENDATION
  // Navigates to home feed for all other notification types
  Future<void> _handleNotificationNavigation(Map<String, dynamic> data) async {
    // Wait for navigator to be ready
    await _waitForNavigatorReady();

    if (_isContentNotification(data)) {
      final mediaContentId = _extractFirstMediaContentId(data);
      if (mediaContentId != null) {
        await _navigateToContent(mediaContentId);
        return;
      }
    }

    // For all other notification types, navigate to home feed
    _navigateToHomeFeed();
  }

  /// Wait for the navigator to be ready before navigating
  /// Also ensures the app has completed initial navigation (past splash screen)
  Future<void> _waitForNavigatorReady() async {
    int attempts = 0;
    const maxAttempts = 100; // 10 seconds max wait

    while (attempts < maxAttempts) {
      final navigator = navigatorKey.currentState;
      if (navigator != null && navigator.canPop()) {
        // Navigator is ready and has routes
        break;
      }

      // Also check if we have a context with a valid route
      if (navigator != null) {
        // Navigator exists, give it a bit more time for routes to settle
        await Future.delayed(const Duration(milliseconds: 100));
        if (navigator.canPop() || attempts > 20) {
          // Either we can pop (meaning we have routes) or we've waited 2 seconds
          break;
        }
      }

      await Future.delayed(const Duration(milliseconds: 100));
      attempts++;
    }

    // Additional delay to ensure UI is fully rendered
    await Future.delayed(const Duration(milliseconds: 300));

    if (kDebugMode && attempts > 0) {
      print('Waited $attempts attempts for navigator to be ready');
    }
  }

  Future<void> registerDeviceToken() async {
    try {
      final fcmToken = await _firebaseMessaging.getToken();
      if (kDebugMode) {
        print('FCM Token: $fcmToken');
      }
      if (fcmToken != null) {
        await _apiService.addDeviceToken(fcmToken);
        if (kDebugMode) {
          print('Device token registered with server.');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to register device token: $e');
      }
    }
  }
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kDebugMode) {
    print("Handling a background message: ${message.messageId}");
  }
}
