import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:geolocator/geolocator.dart';

import 'api_service.dart';

class LocationService {
  StreamSubscription? _positionStream;
  Position? _lastPosition;
  DateTime? _lastUpdateTime;
  final ApiService _apiService = ApiService();

  void startLocationUpdates() {
    locationPermission(
      onSuccess: () async {
        _positionStream = Geolocator.getPositionStream(
                locationSettings: Platform.isAndroid
                    ? AndroidSettings(
                        accuracy: LocationAccuracy.high,
                        distanceFilter: 200,
                        foregroundNotificationConfig: ForegroundNotificationConfig(
                            notificationText: "Location service is running in the background",
                            notificationTitle: "SaveitAI is locating you",
                            enableWakeLock: true),
                      )
                    : AppleSettings(
                        accuracy: LocationAccuracy.high,
                        distanceFilter: 200,
                        pauseLocationUpdatesAutomatically: true,
                        showBackgroundLocationIndicator: true,
                      ))
            .listen((event) async {
          _lastPosition = event;
          _handlePositionUpdate(event);
        });
      },
    );
  }

  void _handlePositionUpdate(Position position) {
    if (_lastPosition == null || _lastUpdateTime == null) {
      _lastPosition = position;
      _lastUpdateTime = DateTime.now();
      _apiService.sendLocationToServer(position);
      return;
    }

    final distance = Geolocator.distanceBetween(
      _lastPosition!.latitude,
      _lastPosition!.longitude,
      position.latitude,
      position.longitude,
    );

    final timeDiff = DateTime.now().difference(_lastUpdateTime!).inSeconds;

    if (timeDiff > 0) {
      final speed = distance / timeDiff; // meters per second

      // If speed is greater than ~45 mph (20 m/s), increase distance filter
      if (speed > 100) {
        // Restart the stream with a larger distance filter
        stopLocationUpdates();
        _startStreamWithFilter(1000); // 1 km
      } else {
        _apiService.sendLocationToServer(position);
      }
      _apiService.sendLocationToServer(position);
    }

    _lastPosition = position;
    _lastUpdateTime = DateTime.now();
  }

  void _startStreamWithFilter(int distanceFilter) {
    final locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: distanceFilter,
    );

    _positionStream = Geolocator.getPositionStream(locationSettings: locationSettings).listen((Position position) {
      _handlePositionUpdate(position);
    });
  }

  void stopLocationUpdates() {
    _positionStream?.cancel();
  }

  locationPermission({VoidCallback? onSuccess}) async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
    }
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        await Geolocator.openAppSettings();
      }
    }

    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      return Future.error('Location permissions are permanently denied, we cannot request permissions.');
    }
    {
      onSuccess?.call();
    }
  }
}
