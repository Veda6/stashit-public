enum ContentType {
  food,
  travel,
  events,
  recipes,
  other,
}

class GeoJsonPoint {
  final double latitude;
  final double longitude;

  GeoJsonPoint({required this.latitude, required this.longitude});

  factory GeoJsonPoint.fromJson(Map<String, dynamic> json) {
    return GeoJsonPoint(
      latitude: json['coordinates'][1] as double,
      longitude: json['coordinates'][0] as double,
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
  final String? schemaVersion;
  final String? title;
  final String? description;
  final String? imageUrl;
  final String? videoUrl;
  final List<String>? categories;
  final List<String>? tags;
  final String? mapUrl;
  final ContentType? contentType;
  final dynamic metadata;
  final String? createdBy;
  final DateTime? createdAt;
  final String? metaDataText;
  final GeoJsonPoint? location;

  MediaContent({
    required this.id,
    this.sourceUrl,
    this.schemaVersion,
    this.title,
    this.description,
    this.imageUrl,
    this.videoUrl,
    this.categories,
    this.tags,
    this.mapUrl,
    this.contentType,
    this.metadata,
    this.createdBy,
    this.createdAt,
    this.metaDataText,
    this.location,
  });

  factory MediaContent.fromJson(Map<String, dynamic> json) {
    return MediaContent(
      id: json['id'] as String,
      sourceUrl: json['sourceUrl'] as String?,
      schemaVersion: json['schemaVersion'] as String?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String?,
      videoUrl: json['videoUrl'] as String?,
      categories: json['categories'] != null ? List<String>.from(json['categories']) : null,
      tags: json['tags'] != null ? List<String>.from(json['tags']) : null,
      mapUrl: json['mapUrl'] as String?,
      contentType: json['contentType'] != null
          ? ContentType.values.firstWhere(
              (e) => e.toString().split('.').last == json['contentType'],
              orElse: () => ContentType.other,
            )
          : null,
      metadata: json['metadata'],
      createdBy: json['createdBy'] as String?,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      metaDataText: json['metaDataText'] as String?,
      location: json['location'] != null ? GeoJsonPoint.fromJson(json['location']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'sourceUrl': sourceUrl,
        'schemaVersion': schemaVersion,
        'title': title,
        'description': description,
        'imageUrl': imageUrl,
        'videoUrl': videoUrl,
        'categories': categories,
        'tags': tags,
        'mapUrl': mapUrl,
        'contentType': contentType?.toString().split('.').last,
        'metadata': metadata,
        'createdBy': createdBy,
        'createdAt': createdAt?.toIso8601String(),
        'metaDataText': metaDataText,
        'location': location?.toJson(),
      };
}
