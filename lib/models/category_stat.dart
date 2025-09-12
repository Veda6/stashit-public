// lib/models/category_stat.dart
import 'dart:ui';

class CategoryStat {
  final int count;
  final List<String> recentTitles;
  final Color categoryColor;
  final String thumbnailUrl;

  final bool hasNotifications;

  CategoryStat({
    required this.count,
    required this.recentTitles,
    required this.categoryColor,
    required this.thumbnailUrl,
    this.hasNotifications = false,
  });

  factory CategoryStat.fromJson(Map<String, dynamic> json) {
    return CategoryStat(
      count: json['count'] ?? 0,
      recentTitles: List<String>.from(json['recentTitles'] ?? []),
      categoryColor: Color(json['categoryColor'] ?? 0xFFCCCCCC),
      thumbnailUrl: json['thumbnailUrl'] ?? '',
      hasNotifications: json['hasNotifications'] ?? false,
    );
  }
}
