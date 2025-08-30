import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ProcessingIndicatorWidget extends StatelessWidget {
  final List<ProcessingStep> steps;
  final bool isVisible;

  const ProcessingIndicatorWidget({
    super.key,
    required this.steps,
    this.isVisible = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.primaryContainer
            .withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 5.w,
                height: 5.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.lightTheme.colorScheme.primary,
                  ),
                ),
              ),
              SizedBox(width: 3.w),
              Text(
                'Processing Content',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          ...steps.map((step) => _buildProcessingStep(step)),
        ],
      ),
    );
  }

  Widget _buildProcessingStep(ProcessingStep step) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Row(
        children: [
          SizedBox(
            width: 4.w,
            height: 4.w,
            child: step.status == ProcessingStatus.completed
                ? CustomIconWidget(
                    iconName: 'check_circle',
                    color: AppTheme.getSuccessColor(true),
                    size: 16,
                  )
                : step.status == ProcessingStatus.inProgress
                    ? CircularProgressIndicator(
                        strokeWidth: 1.5,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          AppTheme.lightTheme.colorScheme.primary,
                        ),
                      )
                    : CustomIconWidget(
                        iconName: 'radio_button_unchecked',
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        size: 16,
                      ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              step.description,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: step.status == ProcessingStatus.completed
                    ? AppTheme.getSuccessColor(true)
                    : step.status == ProcessingStatus.inProgress
                        ? AppTheme.lightTheme.colorScheme.primary
                        : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                fontWeight: step.status == ProcessingStatus.inProgress
                    ? FontWeight.w500
                    : FontWeight.w400,
              ),
            ),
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
