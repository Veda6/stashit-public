class MediaContent {
  final String id;
  final String url;
  final String? title;
  final String? description;
  final String? contentType;
  final String? imageUrl;
  final List<String>? tags;
  final dynamic metadata;
  // Add any other fields you expect from your backend model

  MediaContent({required this.id, required this.url, this.title, this.description, this.contentType, this.imageUrl, this.tags, this.metadata});

  factory MediaContent.fromJson(Map<String, dynamic> json) {
    return MediaContent(
      id: json['id'] as String,
      url: json['url'] as String,
      title: json['title'] as String?,
      description: json['description'] as String?,
      contentType: json['contentType'] as String?,
      imageUrl: json['imageUrl'] as String?,
      tags: json['tags'] != null ? List<String>.from(json['tags']) : null,
      metadata: json['metadata'] as String?,
    );
  }
}
