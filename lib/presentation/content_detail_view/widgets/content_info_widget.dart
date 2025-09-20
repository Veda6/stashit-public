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
    final dynamic rawContentType = contentData["contentType"];
    final String createdAtString = contentData["createdAt"] as String? ?? '';
    final DateTime saveDate = DateTime.tryParse(createdAtString) ?? DateTime.now();
    final List<String>? highlights = (contentData["highlights"] is List) ? List<String>.from(contentData["highlights"]) : null;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildCategoryBadge(rawContentType),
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
          if (highlights != null && highlights.isNotEmpty) ...[
            SizedBox(height: 1.h),
            Text(
              "Highlights",
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 0.5.h),
            _buildHighlights(highlights),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoryBadge(dynamic rawCategory) {
    final String label = _getContentTypeString(rawCategory);
    final _BadgeStyle badgeStyle = _getCategoryBadgeStyle(label);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: badgeStyle.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: badgeStyle.color,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            badgeStyle.icon,
            color: badgeStyle.color,
            size: 16,
          ),
          SizedBox(width: 1.w),
          Text(
            label,
            style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
              color: badgeStyle.color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _getContentTypeString(dynamic rawCategory) {
    if (rawCategory == null) return 'Miscellaneous';
    final categoryStr = rawCategory.toString().split('.').last;
    if (categoryStr.isEmpty) return 'Miscellaneous';
    final lower = categoryStr.toLowerCase();
    return lower[0].toUpperCase() + lower.substring(1);
  }

  _BadgeStyle _getCategoryBadgeStyle(String category) {
    switch (category.toLowerCase()) {
      case 'travel':
        return _BadgeStyle(
          color: AppTheme.lightTheme.colorScheme.primary,
          icon: Icons.flight,
        );
      case 'food':
        return _BadgeStyle(
          color: AppTheme.getWarningColor(true),
          icon: Icons.restaurant,
        );
      case 'events':
        return _BadgeStyle(
          color: AppTheme.getSuccessColor(true),
          icon: Icons.event,
        );
      case 'education':
        return _BadgeStyle(
          color: AppTheme.lightTheme.colorScheme.tertiary,
          icon: Icons.school,
        );
      default:
        return _BadgeStyle(
          color: AppTheme.lightTheme.colorScheme.secondary,
          icon: Icons.bookmark,
        );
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

  Widget _buildHighlights(List<String> highlights) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: highlights
          .map((highlight) => Padding(
                padding: const EdgeInsets.only(bottom: 4.0),
                child: Text(
                  highlight.replaceFirst(RegExp(r'^•\s*'), ''),
                  style: AppTheme.lightTheme.textTheme.bodyMedium,
                ),
              ))
          .toList(),
    );
  }
}

class _BadgeStyle {
  final Color color;
  final IconData icon;

  const _BadgeStyle({
    required this.color,
    required this.icon,
  });
}
