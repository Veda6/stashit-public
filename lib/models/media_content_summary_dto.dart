/// Content types matching the backend enum
enum ContentType { FOOD, EVENTS, TRAVEL, RECIPE, OTHER }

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
