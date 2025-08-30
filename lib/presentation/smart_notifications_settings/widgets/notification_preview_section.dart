import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class NotificationPreviewSection extends StatefulWidget {
  final Map<String, bool> categoryToggles;
  final Map<String, String> categoryFrequencies;
  final bool isLocationEnabled;
  final bool morningDigest;

  const NotificationPreviewSection({
    super.key,
    required this.categoryToggles,
    required this.categoryFrequencies,
    required this.isLocationEnabled,
    required this.morningDigest,
  });

  @override
  State<NotificationPreviewSection> createState() =>
      _NotificationPreviewSectionState();
}

class _NotificationPreviewSectionState
    extends State<NotificationPreviewSection> {
  final List<Map<String, dynamic>> _sampleNotifications = [
    {
      'type': 'Travel',
      'title': 'Nearby Travel Spot',
      'message':
          'You\'re near Central Park - check out your saved travel content!',
      'icon': 'location_on',
      'time': '2 min ago',
      'isLocationBased': true,
    },
    {
      'type': 'Food',
      'title': 'Restaurant Recommendation',
      'message':
          'Joe\'s Pizza is 0.3 km away - you saved this place last week!',
      'icon': 'restaurant',
      'time': '5 min ago',
      'isLocationBased': true,
    },
    {
      'type': 'Events',
      'title': 'Event Reminder',
      'message': 'Jazz Festival starts in 1 hour at Lincoln Center',
      'icon': 'event',
      'time': '1 hour',
      'isLocationBased': false,
    },
    {
      'type': 'Education',
      'title': 'Morning Digest',
      'message': 'Your daily summary: 3 new articles and 2 courses to explore',
      'icon': 'school',
      'time': '8:00 AM',
      'isLocationBased': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final filteredNotifications = _getFilteredNotifications();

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
                iconName: 'preview',
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
              SizedBox(width: 3.w),
              Text(
                'Notification Preview',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            'Here\'s how your notifications will appear based on your current settings:',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
          ),
          SizedBox(height: 3.h),
          if (filteredNotifications.isEmpty)
            _buildEmptyState()
          else
            ...filteredNotifications
                .map((notification) => _buildNotificationPreview(notification))
                .toList(),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredNotifications() {
    return _sampleNotifications.where((notification) {
      final String type = notification['type'] as String;
      final bool isLocationBased = notification['isLocationBased'] as bool;
      final bool categoryEnabled = widget.categoryToggles[type] ?? true;

      // Filter out location-based notifications if location is disabled
      if (isLocationBased && !widget.isLocationEnabled) {
        return false;
      }

      // Filter out morning digest if disabled
      if (notification['title'] == 'Morning Digest' && !widget.morningDigest) {
        return false;
      }

      return categoryEnabled;
    }).toList();
  }

  Widget _buildEmptyState() {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.getBorderColor(
              Theme.of(context).brightness == Brightness.light),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: 'notifications_off',
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
            size: 48,
          ),
          SizedBox(height: 2.h),
          Text(
            'No notifications will be shown',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                ),
          ),
          Text(
            'Enable categories and permissions to see previews',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationPreview(Map<String, dynamic> notification) {
    final String type = notification['type'] as String;
    final String frequency = widget.categoryFrequencies[type] ?? 'Daily Digest';

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: CustomIconWidget(
              iconName: notification['icon'] as String,
              color: Theme.of(context).colorScheme.onPrimary,
              size: 20,
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      notification['title'] as String,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Spacer(),
                    Text(
                      notification['time'] as String,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.6),
                          ),
                    ),
                  ],
                ),
                SizedBox(height: 0.5.h),
                Text(
                  notification['message'] as String,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.8),
                      ),
                ),
                SizedBox(height: 1.h),
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 2.w, vertical: 0.5.h),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .secondary
                            .withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        type,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.secondary,
                              fontWeight: FontWeight.w500,
                              fontSize: 10.sp,
                            ),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 2.w, vertical: 0.5.h),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .tertiary
                            .withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        frequency,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.tertiary,
                              fontWeight: FontWeight.w500,
                              fontSize: 10.sp,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
