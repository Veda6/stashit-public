enum ContentType { FOOD, EVENTS, TRAVEL, RECIPE, OTHER }

class GeoJsonPoint {
  final double latitude;
  final double longitude;

  GeoJsonPoint({required this.latitude, required this.longitude});

  factory GeoJsonPoint.fromJson(Map<String, dynamic> json) {
    final coords = json['coordinates'];
    if (coords is! List || coords.length < 2) {
      return GeoJsonPoint(latitude: 0.0, longitude: 0.0);
    }
    return GeoJsonPoint(
      latitude: (coords[1] is num) ? coords[1].toDouble() : 0.0,
      longitude: (coords[0] is num) ? coords[0].toDouble() : 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'type': 'Point',
        'coordinates': [longitude, latitude],
      };
}

class MediaContent {
  final String id;
  final String? sourceUrl;
  final String? personalMessage;
  final String? schemaVersion;
  final String? title;
  final String? description;
  final String? imageUrl;
  final String? videoUrl;
  final String? city;
  final List<String>? categories;
  final List<String>? tags;
  final List<String>? userCategories; // User's personal collection tags
  final String? mapUrl;
  final ContentType? contentType;
  final dynamic metadata;
  final String? createdBy;
  final DateTime? createdAt;
  final String? metaDataText;
  final GeoJsonPoint? location;
  bool isFavorite;
  bool excludeFromSuggestions;
  final String? processingLevel; // NONE, QUICK, FULL, SUMMARIZE

  MediaContent({
    required this.id,
    this.sourceUrl,
    this.schemaVersion,
    this.title,
    this.city,
    this.personalMessage,
    this.description,
    this.imageUrl,
    this.videoUrl,
    this.categories,
    this.tags,
    this.userCategories,
    this.mapUrl,
    this.contentType,
    this.metadata,
    this.createdBy,
    this.createdAt,
    this.metaDataText,
    this.location,
    this.isFavorite = false,
    this.excludeFromSuggestions = false,
    this.processingLevel,
  });

  factory MediaContent.fromJson(Map<String, dynamic> json) {
    return MediaContent(
      id: json['id']?.toString() ?? '',
      sourceUrl: json['sourceUrl']?.toString(),
      schemaVersion: json['schemaVersion']?.toString(),
      title: json['title']?.toString(),
      personalMessage: json['personalMessage']?.toString(),
      description: json['description']?.toString(),
      imageUrl: json['imageUrl']?.toString(),
      city: json['city']?.toString(),
      videoUrl: json['videoUrl']?.toString(),
      categories: json['categories'] != null ? List<String>.from((json['categories'] as List).map((e) => e.toString())) : null,
      tags: json['tags'] != null ? List<String>.from((json['tags'] as List).map((e) => e.toString())) : null,
      userCategories: json['userCategories'] != null ? List<String>.from((json['userCategories'] as List).map((e) => e.toString())) : null,
      mapUrl: json['mapUrl']?.toString(),
      contentType: json['contentType'] != null
          ? ContentType.values.firstWhere(
              (e) => e.toString().split('.').last == json['contentType'].toString(),
              orElse: () => ContentType.OTHER,
            )
          : null,
      metadata: json['metadata'],
      createdBy: json['createdBy']?.toString(),
      createdAt: _tryParseDate(json['createdAt']),
      metaDataText: json['metaDataText']?.toString(),
      isFavorite: json['favorite'] ?? json['isFavorite'] ?? false,
      excludeFromSuggestions: json['excludeFromSuggestions'] ?? false,
      location: _tryParseLocation(json['location']),
      processingLevel: json['processingLevel']?.toString(),
    );
  }

  static DateTime? _tryParseDate(dynamic value) {
    if (value == null) return null;
    try {
      return DateTime.parse(value.toString());
    } catch (_) {
      return null;
    }
  }

  static GeoJsonPoint? _tryParseLocation(dynamic value) {
    if (value == null) return null;
    if (value is! Map) return null;
    try {
      return GeoJsonPoint.fromJson(Map<String, dynamic>.from(value));
    } catch (_) {
      return null;
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sourceUrl': sourceUrl,
        'schemaVersion': schemaVersion,
        'personalMessage': personalMessage,
        'title': title,
        'city': city,
        'description': description,
        'imageUrl': imageUrl,
        'videoUrl': videoUrl,
        'categories': categories,
        'tags': tags,
        'userCategories': userCategories,
        'mapUrl': mapUrl,
        'contentType': contentType?.toString().split('.').last,
        'metadata': metadata,
        'createdBy': createdBy,
        'createdAt': createdAt?.toIso8601String(),
        'metaDataText': metaDataText,
        'location': location?.toJson(),
        'isFavorite': isFavorite,
        'excludeFromSuggestions': excludeFromSuggestions,
        'processingLevel': processingLevel,
      };

  /// Whether this content was saved without AI processing
  bool get isNoneLevel => processingLevel == 'NONE';

  /// Whether this content has a valid image URL
  bool get hasValidImage =>
      imageUrl != null && imageUrl!.isNotEmpty && imageUrl!.startsWith('http');
}
