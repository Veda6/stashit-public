import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class PermissionStatusSection extends StatefulWidget {
  final bool hasLocationPermission;
  final bool hasNotificationPermission;
  final Function() onRequestLocationPermission;
  final Function() onRequestNotificationPermission;

  const PermissionStatusSection({
    super.key,
    required this.hasLocationPermission,
    required this.hasNotificationPermission,
    required this.onRequestLocationPermission,
    required this.onRequestNotificationPermission,
  });

  @override
  State<PermissionStatusSection> createState() =>
      _PermissionStatusSectionState();
}

class _PermissionStatusSectionState extends State<PermissionStatusSection> {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.getBorderColor(
              Theme.of(context).brightness == Brightness.light),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'security',
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
              SizedBox(width: 3.w),
              Text(
                'Permission Status',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          _buildPermissionItem(
            'Location Access',
            'Required for location-based alerts and geo-fencing',
            widget.hasLocationPermission,
            'location_on',
            widget.onRequestLocationPermission,
          ),
          SizedBox(height: 2.h),
          _buildPermissionItem(
            'Notifications',
            'Required to receive smart alerts and reminders',
            widget.hasNotificationPermission,
            'notifications',
            widget.onRequestNotificationPermission,
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionItem(
    String title,
    String description,
    bool hasPermission,
    String iconName,
    Function() onRequestPermission,
  ) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: hasPermission
            ? AppTheme.getSuccessColor(
                    Theme.of(context).brightness == Brightness.light)
                .withValues(alpha: 0.1)
            : AppTheme.getWarningColor(
                    Theme.of(context).brightness == Brightness.light)
                .withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: hasPermission
              ? AppTheme.getSuccessColor(
                  Theme.of(context).brightness == Brightness.light)
              : AppTheme.getWarningColor(
                  Theme.of(context).brightness == Brightness.light),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: hasPermission
                ? AppTheme.getSuccessColor(
                    Theme.of(context).brightness == Brightness.light)
                : AppTheme.getWarningColor(
                    Theme.of(context).brightness == Brightness.light),
            size: 24,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    SizedBox(width: 2.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 2.w, vertical: 0.5.h),
                      decoration: BoxDecoration(
                        color: hasPermission
                            ? AppTheme.getSuccessColor(
                                Theme.of(context).brightness ==
                                    Brightness.light)
                            : AppTheme.getWarningColor(
                                Theme.of(context).brightness ==
                                    Brightness.light),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        hasPermission ? 'Granted' : 'Required',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                              fontSize: 10.sp,
                            ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 0.5.h),
                Text(
                  description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.7),
                      ),
                ),
              ],
            ),
          ),
          if (!hasPermission) ...[
            SizedBox(width: 2.w),
            ElevatedButton(
              onPressed: onRequestPermission,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Enable',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
