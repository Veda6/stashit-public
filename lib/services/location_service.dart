import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:geolocator/geolocator.dart';
import 'api_service.dart';

@pragma('vm:entry-point')
void startCallback() {
  print("=========================Background Location Task Started==========================");
  DartPluginRegistrant.ensureInitialized();
  FlutterForegroundTask.setTaskHandler(LocationTaskHandler());
}

class LocationTaskHandler extends TaskHandler {
  final ApiService _apiService = ApiService();
  Position? _lastPosition;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    try {
      _lastPosition = await Geolocator.getCurrentPosition(
        locationSettings: _getLocationSettings(),
      );
      await _apiService.sendLocationToServer(_lastPosition!);
    } catch (e) {
      print("Background Start Error: $e");
    }
  }

  @override
  void onRepeatEvent(DateTime timestamp) async {
    print("Background Location Repeat Event at $timestamp");
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print("Location services disabled on device.");
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: _getLocationSettings(),
      );

      if (_lastPosition == null) {
        _lastPosition = position;
        await _apiService.sendLocationToServer(position);
      } else {
        double distance = Geolocator.distanceBetween(
          _lastPosition!.latitude,
          _lastPosition!.longitude,
          position.latitude,
          position.longitude,
        );

        if (distance >= 200) {
          _lastPosition = position;
          await _apiService.sendLocationToServer(position);
        }
      }
    } catch (e) {
      print("Background Location Repeat Error: $e");
    }
  }

  LocationSettings _getLocationSettings() {
    if (Platform.isAndroid) {
      return AndroidSettings(
        accuracy: LocationAccuracy.high,
        intervalDuration: const Duration(seconds: 15),
        forceLocationManager: true,
      );
    } else if (Platform.isIOS) {
      return AppleSettings(
        accuracy: LocationAccuracy.high,
        activityType: ActivityType.fitness,
        pauseLocationUpdatesAutomatically: false,
        showBackgroundLocationIndicator: true,
      );
    } else {
      return const LocationSettings(accuracy: LocationAccuracy.high);
    }
  }

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {
    print("Background Task Destroyed.");
  }
}

class LocationService {
  void initService() {
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'location_foreground_service',
        channelName: 'Location Tracking',
        channelDescription: 'Tracking location in background',
        channelImportance: NotificationChannelImportance.LOW,
        priority: NotificationPriority.LOW,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: true,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.repeat(15000),
        autoRunOnBoot: true,
        allowWakeLock: true,
        allowWifiLock: true,
      ),
    );
  }

  Future<void> startLocationUpdates() async {
    bool hasPermission = await _handlePermissions();
    if (!hasPermission) return;

    // Initialize the foreground task service
    initService();

    if (await FlutterForegroundTask.isRunningService) return;

    await FlutterForegroundTask.startService(
      notificationTitle: 'SaveitAI Location active',
      notificationText: 'Tracking distance for backend updates',
      callback: startCallback,
    );
  }

  Future<void> stopLocationUpdates() async {
    await FlutterForegroundTask.stopService();
  }

  Future<bool> _handlePermissions() async {
    // 1. Check Service Status
    bool isLocationServiceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!isLocationServiceEnabled) {
      print("Location services are disabled.");
      await Geolocator.openLocationSettings();
      return false;
    }

    // 2. Permissions Check (must do this before calling getLocationAccuracy)
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      print("Location permission is permanently denied.");
      await Geolocator.openAppSettings();
      return false;
    }

    if (permission == LocationPermission.denied) {
      print("Location permission denied.");
      await Geolocator.openAppSettings();
      return false;
    }

    // 3. Check Accuracy Level (safe to call now)
    try {
      LocationAccuracyStatus accuracy = await Geolocator.getLocationAccuracy();
      if (accuracy == LocationAccuracyStatus.reduced) {
        print("Precise location is disabled. Tracking may be inaccurate.");
        // Optionally prompt user to enable precise location
      }
    } catch (e) {
      // Safe to continue if accuracy cannot be determined
      print("Could not get location accuracy: $e");
    }

    // 4. Android Battery Optimization (guarded)
    if (Platform.isAndroid) {
      try {
        if (!await FlutterForegroundTask.isIgnoringBatteryOptimizations) {
          await FlutterForegroundTask.requestIgnoreBatteryOptimization();
        }
      } catch (e) {
        print("Battery optimization check/request failed: $e");
      }
    }

    // 5. Ensure Always permission for background
    if (permission == LocationPermission.always) {
      return true;
    } else {
      print("Background tracking requires 'Always' location permission.");
      await Geolocator.openAppSettings();
      return false;
    }
  }
}
