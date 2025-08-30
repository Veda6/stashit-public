import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CustomTagChipWidget extends StatelessWidget {
  final String tagName;
  final int itemCount;
  final Color tagColor;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  const CustomTagChipWidget({
    Key? key,
    required this.tagName,
    required this.itemCount,
    required this.tagColor,
    required this.onTap,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(right: 2.w),
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: tagColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: tagColor.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Tag icon
            Container(
              width: 4.w,
              height: 4.w,
              decoration: BoxDecoration(
                color: tagColor,
                shape: BoxShape.circle,
              ),
            ),
            SizedBox(width: 2.w),
            // Tag name
            Text(
              tagName,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: isDark
                        ? AppTheme.textPrimaryDark
                        : AppTheme.textPrimaryLight,
                    fontWeight: FontWeight.w500,
                  ),
            ),
            SizedBox(width: 1.w),
            // Item count
            Container(
              padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 0.2.h),
              decoration: BoxDecoration(
                color: tagColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                itemCount.toString(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: tagColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 10.sp,
                    ),
              ),
            ),
            // Delete button (if provided)
            if (onDelete != null) ...[
              SizedBox(width: 1.w),
              GestureDetector(
                onTap: onDelete,
                child: CustomIconWidget(
                  iconName: 'close',
                  size: 16,
                  color: isDark
                      ? AppTheme.textSecondaryDark
                      : AppTheme.textSecondaryLight,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
