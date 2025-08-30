import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class EmptyCategoryPlaceholder extends StatelessWidget {
  final String categoryName;
  final VoidCallback onSaveContent;

  const EmptyCategoryPlaceholder({
    Key? key,
    required this.categoryName,
    required this.onSaveContent,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Empty state icon
          Container(
            width: 20.w,
            height: 20.w,
            decoration: BoxDecoration(
              color: (isDark ? AppTheme.primaryDark : AppTheme.primaryLight)
                  .withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: 'folder_open',
                size: 40,
                color: isDark ? AppTheme.primaryDark : AppTheme.primaryLight,
              ),
            ),
          ),
          SizedBox(height: 3.h),
          // Empty state title
          Text(
            'No $categoryName Content Yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppTheme.textPrimaryDark
                      : AppTheme.textPrimaryLight,
                ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 1.h),
          // Empty state description
          Text(
            'Start saving content to see it organized here. Share links, articles, and media to build your collection.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? AppTheme.textSecondaryDark
                      : AppTheme.textSecondaryLight,
                ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 3.h),
          // Save content button
          ElevatedButton.icon(
            onPressed: onSaveContent,
            icon: CustomIconWidget(
              iconName: 'add',
              size: 20,
              color: Colors.white,
            ),
            label: const Text('Save Content'),
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.5.h),
            ),
          ),
        ],
      ),
    );
  }
}
