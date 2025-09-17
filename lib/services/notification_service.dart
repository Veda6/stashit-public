import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart'; // Import for kDebugMode
import 'api_service.dart';

class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final ApiService _apiService = ApiService();

  /// Initializes permissions and sets up foreground/background message listeners.
  /// This is SAFE to call on app startup BEFORE login.
  Future<void> initNotifications() async {
    // Request permission for iOS
    await _firebaseMessaging.requestPermission();

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('Got a message whilst in the foreground!');
        print('Message data: ${message.data}');
      }
      if (message.notification != null) {
        if (kDebugMode) {
          print('Message also contained a notification: ${message.notification}');
        }
        // You can show a local notification here if you want
      }
    });

    // Handle when a notification is tapped and the app is opened
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('A new onMessageOpenedApp event was published!');
      }
      // TODO: Navigate to a specific screen based on the notification
    });

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }

  /// Gets the FCM token and sends it to your API.
  /// This must ONLY be called AFTER a user is successfully authenticated.
  Future<void> registerDeviceToken() async {
    try {
      final fcmToken = await _firebaseMessaging.getToken();
      if (kDebugMode) {
        print('FCM Token: $fcmToken');
      }
      if (fcmToken != null) {
        // This is the authenticated call that was previously failing
        await _apiService.addDeviceToken(fcmToken);
        if (kDebugMode) {
          print('Device token registered with server.');
        }
      }
    } catch (e) {
      // We can just log this. If it fails, it will retry on next login/app start.
      if (kDebugMode) {
        print('Failed to register device token: $e');
      }
    }
  }
}

// This function needs to be a top-level function (outside of any class)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kDebugMode) {
    print("Handling a background message: ${message.messageId}");
  }
}
