import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class EnrichedMetadataWidget extends StatelessWidget {
  final Map<String, dynamic> contentData;
  final VoidCallback? onMapPressed;
  final VoidCallback? onMenuPressed;
  final VoidCallback? onTicketPressed;
  final VoidCallback? onCalendarPressed;

  const EnrichedMetadataWidget({
    super.key,
    required this.contentData,
    this.onMapPressed,
    this.onMenuPressed,
    this.onTicketPressed,
    this.onCalendarPressed,
  });

  @override
  Widget build(BuildContext context) {
    final String category = contentData["category"] as String;

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Details",
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 2.h),
          _buildCategorySpecificContent(category),
        ],
      ),
    );
  }

  Widget _buildCategorySpecificContent(String category) {
    switch (category.toLowerCase()) {
      case 'travel':
        return _buildTravelContent();
      case 'food':
        return _buildFoodContent();
      case 'events':
        return _buildEventContent();
      case 'education':
        return _buildEducationContent();
      default:
        return _buildMiscellaneousContent();
    }
  }

  Widget _buildTravelContent() {
    final travelData = contentData["metadata"] as Map<String, dynamic>?;
    if (travelData == null) return const SizedBox.shrink();

    return Column(
      children: [
        _buildInfoRow(
          icon: 'location_on',
          title: "Address",
          value: travelData["address"] as String? ?? "Not available",
        ),
        SizedBox(height: 1.5.h),
        _buildInfoRow(
          icon: 'wb_sunny',
          title: "Weather",
          value: travelData["weather"] as String? ?? "Check locally",
        ),
        SizedBox(height: 1.5.h),
        _buildInfoRow(
          icon: 'people',
          title: "Crowd Level",
          value: travelData["crowdLevel"] as String? ?? "Unknown",
        ),
        SizedBox(height: 1.5.h),
        _buildInfoRow(
          icon: 'star',
          title: "Rating",
          value: "${travelData["rating"] ?? "N/A"}/5",
        ),
        if (onMapPressed != null) ...[
          SizedBox(height: 2.h),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onMapPressed,
              icon: CustomIconWidget(
                iconName: 'map',
                color: Colors.white,
                size: 18,
              ),
              label: const Text("View on Maps"),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFoodContent() {
    final foodData = contentData["metadata"] as Map<String, dynamic>?;
    if (foodData == null) return const SizedBox.shrink();

    return Column(
      children: [
        _buildInfoRow(
          icon: 'restaurant',
          title: "Restaurant",
          value: foodData["restaurant"] as String? ?? "Not specified",
        ),
        SizedBox(height: 1.5.h),
        _buildInfoRow(
          icon: 'star',
          title: "Rating",
          value: "${foodData["rating"] ?? "N/A"}/5",
        ),
        SizedBox(height: 1.5.h),
        _buildInfoRow(
          icon: 'restaurant_menu',
          title: "Best Dishes",
          value:
              (foodData["bestDishes"] as List?)?.join(", ") ?? "Not available",
        ),
        if (foodData["menuLink"] != null) ...[
          SizedBox(height: 2.h),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onMenuPressed,
              icon: CustomIconWidget(
                iconName: 'menu_book',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 18,
              ),
              label: const Text("View Menu"),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEventContent() {
    final eventData = contentData["metadata"] as Map<String, dynamic>?;
    if (eventData == null) return const SizedBox.shrink();

    return Column(
      children: [
        _buildInfoRow(
          icon: 'event',
          title: "Date & Time",
          value: eventData["dateTime"] as String? ?? "TBD",
        ),
        SizedBox(height: 1.5.h),
        _buildInfoRow(
          icon: 'place',
          title: "Venue",
          value: eventData["venue"] as String? ?? "Not specified",
        ),
        SizedBox(height: 1.5.h),
        _buildInfoRow(
          icon: 'attach_money',
          title: "Price",
          value: eventData["price"] as String? ?? "Free",
        ),
        SizedBox(height: 2.h),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onTicketPressed,
                icon: CustomIconWidget(
                  iconName: 'confirmation_number',
                  color: Colors.white,
                  size: 18,
                ),
                label: const Text("Get Tickets"),
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onCalendarPressed,
                icon: CustomIconWidget(
                  iconName: 'calendar_today',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 18,
                ),
                label: const Text("Add to Calendar"),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEducationContent() {
    final eduData = contentData["metadata"] as Map<String, dynamic>?;
    if (eduData == null) return const SizedBox.shrink();

    return Column(
      children: [
        _buildInfoRow(
          icon: 'school',
          title: "Source",
          value: eduData["source"] as String? ?? "Unknown",
        ),
        SizedBox(height: 1.5.h),
        _buildInfoRow(
          icon: 'verified',
          title: "Credibility",
          value: eduData["credibility"] as String? ?? "Not verified",
        ),
        SizedBox(height: 1.5.h),
        _buildInfoRow(
          icon: 'schedule',
          title: "Reading Time",
          value: eduData["readingTime"] as String? ?? "Unknown",
        ),
      ],
    );
  }

  Widget _buildMiscellaneousContent() {
    return _buildInfoRow(
      icon: 'info',
      title: "Type",
      value: "General Content",
    );
  }

  Widget _buildInfoRow({
    required String icon,
    required String title,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomIconWidget(
          iconName: icon,
          color: AppTheme.lightTheme.colorScheme.primary,
          size: 20,
        ),
        SizedBox(width: 3.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                value,
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
