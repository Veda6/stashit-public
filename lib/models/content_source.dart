// lib/models/content_source.dart

class ContentSource {
  final bool isFromSavedContent;
  final String? savedContentId;
  final String? externalUrl;
  final String? attribution;

  const ContentSource({
    this.isFromSavedContent = false,
    this.savedContentId,
    this.externalUrl,
    this.attribution,
  });

  factory ContentSource.fromJson(Map<String, dynamic> json) => ContentSource(
        isFromSavedContent: json['isFromSavedContent'] ?? false,
        savedContentId: json['savedContentId'],
        externalUrl: json['externalUrl'],
        attribution: json['attribution'],
      );

  Map<String, dynamic> toJson() => {
        'isFromSavedContent': isFromSavedContent,
        'savedContentId': savedContentId,
        'externalUrl': externalUrl,
        'attribution': attribution,
      };

  ContentSource copyWith({
    bool? isFromSavedContent,
    String? savedContentId,
    String? externalUrl,
    String? attribution,
  }) {
    return ContentSource(
      isFromSavedContent: isFromSavedContent ?? this.isFromSavedContent,
      savedContentId: savedContentId ?? this.savedContentId,
      externalUrl: externalUrl ?? this.externalUrl,
      attribution: attribution ?? this.attribution,
    );
  }
}
