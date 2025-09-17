import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class ContentInfoWidget extends StatelessWidget {
  final Map<String, dynamic> contentData;

  const ContentInfoWidget({
    super.key,
    required this.contentData,
  });

  @override
  Widget build(BuildContext context) {
    final String category = _getCategoryString(contentData["category"]);

    final String createdAtString = contentData["createdAt"] as String? ?? '';
    final DateTime saveDate = DateTime.tryParse(createdAtString) ?? DateTime.now();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: _getCategoryColor(category).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _getCategoryColor(category),
                    width: 1,
                  ),
                ),
                child: Text(
                  category,
                  style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                    color: _getCategoryColor(category),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                _formatDate(saveDate),
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            contentData["title"] as String,
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          if (contentData["description"] != null) ...[
            SizedBox(height: 1.h),
            Text(
              contentData["description"] as String,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }

  String _getCategoryString(dynamic rawCategory) {
    if (rawCategory == null) {
      return 'Miscellaneous';
    }
    // If it's already a string, just return it
    if (rawCategory is String) {
      return rawCategory.isNotEmpty ? rawCategory : 'Miscellaneous';
    }

    // Handle enums (e.g., ContentType.food) by getting the last part
    String categoryStr = rawCategory.toString().split('.').last;

    if (categoryStr.isEmpty) {
      return 'Miscellaneous';
    }

    // Capitalize the first letter (e.g., "food" -> "Food")
    return categoryStr[0].toUpperCase() + categoryStr.substring(1);
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'travel':
        return const Color(0xFF2196F3);
      case 'food':
        return const Color(0xFFFF9800);
      case 'events':
        return const Color(0xFF9C27B0);
      case 'education':
        return const Color(0xFF4CAF50);
      default:
        return AppTheme.lightTheme.colorScheme.primary;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return "Today";
    } else if (difference.inDays == 1) {
      return "Yesterday";
    } else if (difference.inDays < 7) {
      return "${difference.inDays} days ago";
    } else {
      return "${date.day}/${date.month}/${date.year}";
    }
  }
}
