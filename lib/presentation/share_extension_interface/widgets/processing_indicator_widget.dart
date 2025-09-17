import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ProcessingIndicatorWidget extends StatelessWidget {
  final bool isVisible;
  final String? message;
  final bool isLoading;
  final bool isError;
  final bool isSuccess;

  const ProcessingIndicatorWidget({
    super.key,
    this.isVisible = true,
    this.message,
    this.isLoading = false,
    this.isError = false,
    this.isSuccess = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();

    Color color = AppTheme.lightTheme.colorScheme.primary;
    Widget iconWidget;

    if (isLoading) {
      color = AppTheme.lightTheme.colorScheme.primary;
      iconWidget = SizedBox(
        width: 5.w,
        height: 5.w,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      );
    } else if (isError) {
      color = AppTheme.lightTheme.colorScheme.error;
      iconWidget = CustomIconWidget(iconName: 'error_outline', color: color, size: 24);
    } else if (isSuccess) {
      color = AppTheme.getSuccessColor(true);
      iconWidget = CustomIconWidget(iconName: 'check_circle_outline', color: color, size: 24);
    } else {
      // Default state if visible but not loading/error/success (shouldn't really happen with new logic)
      color = AppTheme.lightTheme.colorScheme.primary;
      iconWidget = CustomIconWidget(iconName: 'info', color: color, size: 24);
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              iconWidget,
              SizedBox(width: 3.w),
              Expanded(
                child: Text(
                  message ?? 'Processing Content',
                  style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class ProcessingStep {
  final String description;
  final ProcessingStatus status;

  ProcessingStep({
    required this.description,
    required this.status,
  });
}

enum ProcessingStatus {
  pending,
  inProgress,
  completed,
}
