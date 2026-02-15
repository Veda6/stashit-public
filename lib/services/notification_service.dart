import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart'; // Import for kDebugMode
import 'package:saveitai/services/global_navigator.dart';
import '../routes/app_routes.dart';
import 'api_service.dart';
import 'global_navigator.dart' as GlobalNavigator;

class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final ApiService _apiService = ApiService();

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

  // CHANGE: New private method to handle navigation logic.
  void _handleNotificationNavigation(Map<String, dynamic> data) {
    if (data.containsKey('mediaContentId')) {
      final mediaContentId = data['mediaContentId'];
      if (kDebugMode) {
        print('Navigating to content with ID: $mediaContentId');
      }
      // Use the global navigator key to navigate without a build context.
      GlobalNavigator.navigatorKey.currentState?.pushNamed(
        AppRoutes.contentDetailView,
        arguments: mediaContentId,
      );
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
