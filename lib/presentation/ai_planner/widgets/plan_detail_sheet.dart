// lib/presentation/ai_planner/widgets/plan_detail_sheet.dart

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/app_export.dart';
import '../models/chat_message.dart';

class PlanDetailSheet extends StatelessWidget {
  final TripPlan plan;
  final VoidCallback? onViewMap;
  final VoidCallback? onSavePlan;
  final Function(PlanActivity)? onActivityTap;

  const PlanDetailSheet({
    Key? key,
    required this.plan,
    this.onViewMap,
    this.onSavePlan,
    this.onActivityTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: EdgeInsets.only(top: 1.5.h),
                width: 12.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Header
              Padding(
                padding: EdgeInsets.all(4.w),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            plan.title,
                            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            plan.description,
                            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              // Summary chips
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Row(
                  children: [
                    _buildSummaryChip(
                      '${plan.days.length} ${plan.days.length == 1 ? 'Day' : 'Days'}',
                      Icons.calendar_today,
                    ),
                    SizedBox(width: 2.w),
                    if (plan.totalDistance != null)
                      _buildSummaryChip(
                        '${plan.totalDistance!.toStringAsFixed(1)} km',
                        Icons.route,
                      ),
                    SizedBox(width: 2.w),
                    if (plan.weatherSummary != null)
                      _buildSummaryChip(
                        plan.weatherSummary!,
                        Icons.wb_sunny_outlined,
                      ),
                    if (plan.estimatedBudget != null) ...[
                      SizedBox(width: 2.w),
                      _buildSummaryChip(
                        plan.estimatedBudget!,
                        Icons.attach_money,
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 2.h),
              // Days list
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  itemCount: plan.days.length,
                  itemBuilder: (context, index) {
                    return _buildDayCard(context, plan.days[index]);
                  },
                ),
              ),
              // Action buttons
              Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: Offset(0, -4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onViewMap,
                        icon: Icon(Icons.map_outlined),
                        label: Text('View Route'),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 1.5.h),
                          side: BorderSide(
                            color: AppTheme.lightTheme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onSavePlan,
                        icon: Icon(Icons.bookmark_add),
                        label: Text('Save Plan'),
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 1.5.h),
                          backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryChip(String label, IconData icon) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: AppTheme.lightTheme.colorScheme.primary,
          ),
          SizedBox(width: 1.w),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: AppTheme.lightTheme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayCard(BuildContext context, PlanDay day) {
    return Container(
      margin: EdgeInsets.only(bottom: 3.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Day header
          Container(
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.lightTheme.colorScheme.primary,
                  AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              day.dayLabel,
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(height: 2.h),
          // Activities timeline
          ...day.activities.asMap().entries.map((entry) {
            final index = entry.key;
            final activity = entry.value;
            final isLast = index == day.activities.length - 1;
            return _buildActivityItem(context, activity, isLast);
          }),
        ],
      ),
    );
  }

  Widget _buildActivityItem(BuildContext context, PlanActivity activity, bool isLast) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _getTimeOfDayColor(activity.timeOfDay),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: _getTimeOfDayColor(activity.timeOfDay).withValues(alpha: 0.3),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
                  ),
                ),
            ],
          ),
          SizedBox(width: 3.w),
          // Activity card
          Expanded(
            child: GestureDetector(
              onTap: () => onActivityTap?.call(activity),
              child: Container(
                margin: EdgeInsets.only(bottom: 2.h),
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: activity.isFromSavedContent ? AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.3) : AppTheme.getBorderColor(true),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 60,
                        height: 60,
                        child: activity.imageUrl != null
                            ? CachedNetworkImage(
                                imageUrl: activity.imageUrl!,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => _buildPlaceholder(activity),
                                errorWidget: (context, url, error) => _buildPlaceholder(activity),
                              )
                            : _buildPlaceholder(activity),
                      ),
                    ),
                    SizedBox(width: 3.w),
                    // Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                activity.time,
                                style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                                  color: _getTimeOfDayColor(activity.timeOfDay),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (activity.duration != null) ...[
                                Text(
                                  ' · ',
                                  style: TextStyle(
                                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  activity.duration!,
                                  style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                              Spacer(),
                              if (activity.isFromSavedContent)
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.3.h),
                                  decoration: BoxDecoration(
                                    color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.bookmark,
                                        size: 12,
                                        color: AppTheme.lightTheme.colorScheme.primary,
                                      ),
                                      SizedBox(width: 1.w),
                                      Text(
                                        'Saved',
                                        style: TextStyle(
                                          fontSize: 10.sp,
                                          color: AppTheme.lightTheme.colorScheme.primary,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            activity.title,
                            style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (activity.description != null) ...[
                            SizedBox(height: 0.3.h),
                            Text(
                              activity.description!,
                              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          if (activity.weather != null) ...[
                            SizedBox(height: 0.5.h),
                            Row(
                              children: [
                                Icon(
                                  Icons.wb_sunny_outlined,
                                  size: 14,
                                  color: Colors.orange,
                                ),
                                SizedBox(width: 1.w),
                                Text(
                                  activity.weather!,
                                  style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholder(PlanActivity activity) {
    return Container(
      color: _getTimeOfDayColor(activity.timeOfDay).withValues(alpha: 0.1),
      child: Center(
        child: Icon(
          _getCategoryIcon(activity.category),
          color: _getTimeOfDayColor(activity.timeOfDay),
          size: 24,
        ),
      ),
    );
  }

  Color _getTimeOfDayColor(String timeOfDay) {
    switch (timeOfDay.toLowerCase()) {
      case 'morning':
        return Colors.orange;
      case 'afternoon':
        return Colors.blue;
      case 'evening':
        return Colors.purple;
      default:
        return AppTheme.lightTheme.colorScheme.primary;
    }
  }

  IconData _getCategoryIcon(String? category) {
    switch (category?.toLowerCase()) {
      case 'food':
      case 'restaurant':
        return Icons.restaurant;
      case 'travel':
        return Icons.flight;
      case 'events':
        return Icons.event;
      case 'nature':
      case 'hiking':
        return Icons.park;
      case 'shopping':
        return Icons.shopping_bag;
      case 'entertainment':
        return Icons.movie;
      default:
        return Icons.place;
    }
  }
}
