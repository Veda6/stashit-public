// Content types are defined in media_content.dart
// Import ContentType from there if needed in this file

enum NotificationType { NEW_CONTENT_SUCCESS, NEW_CONTENT_FAILURE, CONTENT_RECOMMENDATION, USER_ENGAGEMENT, SYSTEM_ALERT }

/// DTO class matching the backend MediaContentSummaryDTO
class MediaContentSummaryDTO {
  final String id;
  final String title;
  final String? imageUrl;

  MediaContentSummaryDTO({
    required this.id,
    required this.title,
    this.imageUrl,
  });

  factory MediaContentSummaryDTO.fromJson(Map<String, dynamic> json) {
    return MediaContentSummaryDTO(
      id: json['id'] as String,
      title: json['title'] as String,
      imageUrl: json['imageUrl'] as String?,
    );
  }
}
