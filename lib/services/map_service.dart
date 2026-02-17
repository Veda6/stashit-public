// Map Service Abstraction
// This allows easy switching between OpenStreetMap and Google Maps

import 'package:latlong2/latlong.dart';

/// Map provider enum for future extensibility
enum MapProvider { openStreetMap, googleMaps }

/// Abstract map service interface
abstract class MapService {
  /// Get the tile layer URL template
  String getTileLayerUrl();

  /// Get attribution text
  String getAttribution();

  /// Calculate distance between two points in kilometers
  double calculateDistance(LatLng point1, LatLng point2);
}

/// OpenStreetMap implementation (FREE)
class OpenStreetMapService implements MapService {
  @override
  String getTileLayerUrl() {
    return 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  }

  @override
  String getAttribution() {
    return '© OpenStreetMap contributors';
  }

  @override
  double calculateDistance(LatLng point1, LatLng point2) {
    const Distance distance = Distance();
    return distance.as(LengthUnit.Kilometer, point1, point2);
  }
}

/// Google Maps implementation placeholder (for future use)
/// Note: Requires google_maps_flutter package and API key
class GoogleMapsService implements MapService {
  final String? apiKey;

  GoogleMapsService({this.apiKey});

  @override
  String getTileLayerUrl() {
    // Google Maps uses a different approach with google_maps_flutter package
    // This URL is for reference only
    return 'https://maps.googleapis.com/maps/api/staticmap';
  }

  @override
  String getAttribution() {
    return '© Google Maps';
  }

  @override
  double calculateDistance(LatLng point1, LatLng point2) {
    const Distance distance = Distance();
    return distance.as(LengthUnit.Kilometer, point1, point2);
  }
}

/// Map service factory
class MapServiceFactory {
  static MapService create(MapProvider provider, {String? apiKey}) {
    switch (provider) {
      case MapProvider.googleMaps:
        return GoogleMapsService(apiKey: apiKey);
      case MapProvider.openStreetMap:
        return OpenStreetMapService();
    }
  }
}

/// Current map configuration
class MapConfig {
  // Change this to switch map providers
  static const MapProvider currentProvider = MapProvider.openStreetMap;

  // Google Maps API key (set this when switching to Google Maps)
  static const String? googleMapsApiKey = null;

  static MapService getService() {
    return MapServiceFactory.create(currentProvider, apiKey: googleMapsApiKey);
  }
}
