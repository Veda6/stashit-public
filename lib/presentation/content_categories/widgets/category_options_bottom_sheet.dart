import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CategoryOptionsBottomSheet extends StatelessWidget {
  final String categoryName;
  final Color currentColor;
  final VoidCallback onRename;
  final VoidCallback onChangeColor;
  final VoidCallback onNotificationSettings;
  final VoidCallback onDelete;

  const CategoryOptionsBottomSheet({
    Key? key,
    required this.categoryName,
    required this.currentColor,
    required this.onRename,
    required this.onChangeColor,
    required this.onNotificationSettings,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 12.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 2.h),
          // Header
          Row(
            children: [
              Container(
                width: 8.w,
                height: 8.w,
                decoration: BoxDecoration(
                  color: currentColor,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  categoryName,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppTheme.textPrimaryDark
                            : AppTheme.textPrimaryLight,
                      ),
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          // Options
          _buildOptionTile(
            context,
            icon: 'edit',
            title: 'Rename Category',
            subtitle: 'Change the category name',
            onTap: onRename,
          ),
          _buildOptionTile(
            context,
            icon: 'palette',
            title: 'Change Color',
            subtitle: 'Pick a new color theme',
            onTap: onChangeColor,
          ),
          _buildOptionTile(
            context,
            icon: 'notifications',
            title: 'Notification Settings',
            subtitle: 'Manage alerts for this category',
            onTap: onNotificationSettings,
          ),
          _buildOptionTile(
            context,
            icon: 'delete',
            title: 'Delete Category',
            subtitle: 'Remove this category permanently',
            onTap: onDelete,
            isDestructive: true,
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildOptionTile(
    BuildContext context, {
    required String icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDestructive
        ? (isDark ? AppTheme.errorDark : AppTheme.errorLight)
        : (isDark ? AppTheme.textPrimaryDark : AppTheme.textPrimaryLight);
    final iconColor = isDestructive
        ? (isDark ? AppTheme.errorDark : AppTheme.errorLight)
        : (isDark ? AppTheme.textSecondaryDark : AppTheme.textSecondaryLight);

    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
      leading: CustomIconWidget(
        iconName: icon,
        size: 24,
        color: iconColor,
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w500,
            ),
      ),
      subtitle: Text(
        subtitle,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: isDark
                  ? AppTheme.textSecondaryDark
                  : AppTheme.textSecondaryLight,
            ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
