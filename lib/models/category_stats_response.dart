// lib/models/category_stats_response.dart
import 'category_stat.dart';

class CategoryStatsResponse {
  final Map<String, CategoryStat> categories;

  CategoryStatsResponse({required this.categories});

  factory CategoryStatsResponse.fromJson(Map<String, dynamic> json) {
    final map = <String, CategoryStat>{};
    json.forEach((key, value) {
      map[key] = CategoryStat.fromJson(value);
    });
    return CategoryStatsResponse(categories: map);
  }
}
