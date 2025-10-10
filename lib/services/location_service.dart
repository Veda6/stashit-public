import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import 'api_service.dart';

class LocationService {
  StreamSubscription<Position>? _positionStream;
  Position? _lastPosition;
  DateTime? _lastUpdateTime;
  final ApiService _apiService = ApiService();

  Future<void> startLocationUpdates() async {
    final permission = await _checkPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return;
    }

    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 200, // Start with a 200-meter filter
    );

    _positionStream = Geolocator.getPositionStream(locationSettings: locationSettings).listen((Position position) {
      _handlePositionUpdate(position);
    });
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
      // if (speed > 100) {
      //   // Restart the stream with a larger distance filter
      //   stopLocationUpdates();
      //   _startStreamWithFilter(1000); // 1 km
      // } else {
      //   _apiService.sendLocationToServer(position);
      // }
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

  Future<LocationPermission> _checkPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error('Location permissions are permanently denied, we cannot request permissions.');
    }

    return permission;
  }
}
