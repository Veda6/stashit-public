// models/profile_stats_response.dart
class ProfileStatsResponse {
  final int savedItemCount;
  final int categoryCount;

  ProfileStatsResponse({
    required this.savedItemCount,
    required this.categoryCount,
  });

  factory ProfileStatsResponse.fromJson(Map<String, dynamic> json) {
    return ProfileStatsResponse(
      savedItemCount: json['savedItemCount'] ?? 0,
      categoryCount: json['categoryCount'] ?? 0,
    );
  }
}
