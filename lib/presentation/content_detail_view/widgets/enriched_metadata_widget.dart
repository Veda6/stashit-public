import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../icon_mapper.dart';
import '../../../key_formatter.dart';

class EnrichedMetadataWidget extends StatelessWidget {
  final Map<String, dynamic> contentData;
  final VoidCallback? onMapPressed;
  final VoidCallback? onMenuPressed;
  final VoidCallback? onTicketPressed;
  final VoidCallback? onCalendarPressed;
  final Map<String, dynamic> metadata;

  const EnrichedMetadataWidget({
    super.key,
    required this.contentData,
    this.onMapPressed,
    this.onMenuPressed,
    this.onTicketPressed,
    this.onCalendarPressed,
    required this.metadata,
  });

  String _getCategoryString(dynamic rawCategory) {
    if (rawCategory == null) {
      return 'Miscellaneous';
    }
    // If it's already a string, just return it
    if (rawCategory is String) {
      return rawCategory.isNotEmpty ? rawCategory : 'Miscellaneous';
    }

    // Handle enums (e.g., ContentType.food) by getting the last part
    String categoryStr = rawCategory.toString().split('.').last;

    if (categoryStr.isEmpty) {
      return 'Miscellaneous';
    }

    // Capitalize the first letter (e.g., "food" -> "Food")
    return categoryStr[0].toUpperCase() + categoryStr.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final String category = _getCategoryString(contentData["category"]);

    final validEntries = metadata.entries.where((entry) {
      if (entry.value == null) return false;
      if (entry.value is String && (entry.value as String).isEmpty) return false;
      if (entry.value is List && (entry.value as List).isEmpty) return false;
      return true;
    }).toList();

    if (validEntries.isEmpty) {
      return const Center(
        child: Text(
          'No additional details available.',
          style: TextStyle(fontStyle: FontStyle.italic),
        ),
      );
    }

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
          // --- NEW: Generic List Builder ---
          // This replaces _buildCategorySpecificContent()
          ListView.builder(
            itemCount: validEntries.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final entry = validEntries[index];
              final key = entry.key;
              final value = entry.value;

              // Get icon and title from our new helpers
              final String iconName = getIconForKey(key);
              final String title = formatKey(key);

              // Re-use your existing _buildInfoRow!
              return Padding(
                // Add padding between items
                padding: EdgeInsets.only(bottom: 1.5.h),
                child: _buildInfoRow(
                  icon: iconName,
                  title: title,
                  value: value,
                ),
              );
            },
          ),
          SizedBox(height: 2.h), // Spacing before buttons
          _buildCategorySpecificButtons(category),
        ],
      ),
    );
  }

  Widget _buildCategorySpecificButtons(String category) {
    switch (category.toLowerCase()) {
      case 'travel':
        if (onMapPressed != null) {
          // You can replace this with your actual button widget
          return _buildActionButton(
            text: "View on Map",
            onPressed: onMapPressed!,
            icon: 'map',
          );
        }
        return const SizedBox.shrink();

      case 'food':
        // The menu button logic now checks the top-level `metadata` map
        if (onMenuPressed != null && metadata.containsKey("menuLink") && metadata["menuLink"] != null) {
          // You can replace this with your actual button widget
          return _buildActionButton(
            text: "View Menu",
            onPressed: onMenuPressed!,
            icon: 'restaurant_menu',
          );
        }
        return const SizedBox.shrink();

      case 'events':
        // This assumes you have logic for two buttons
        if (onTicketPressed == null && onCalendarPressed == null) {
          return const SizedBox.shrink();
        }
        return Row(
          children: [
            if (onTicketPressed != null)
              Expanded(
                // You can replace this with your actual button widget
                child: _buildActionButton(
                  text: "Get Tickets",
                  onPressed: onTicketPressed!,
                  icon: 'confirmation_number',
                ),
              ),
            if (onTicketPressed != null && onCalendarPressed != null) SizedBox(width: 2.w),
            if (onCalendarPressed != null)
              Expanded(
                // You can replace this with your actual button widget
                child: _buildActionButton(
                  text: "Add to Calendar",
                  onPressed: onCalendarPressed!,
                  icon: 'event',
                ),
              ),
          ],
        );

      default:
        // No buttons for other categories
        return const SizedBox.shrink();
    }
  }

  Widget _buildActionButton({
    required String text,
    required VoidCallback onPressed,
    required String icon,
  }) {
    // This is a placeholder style based on your theme
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: CustomIconWidget(
        iconName: icon,
        color: AppTheme.lightTheme.colorScheme.onPrimary,
        size: 18,
      ),
      label: Text(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 2.w),
      ),
    );
  }

  Widget _buildEventContent() {
    final eventData = contentData["metadata"] as Map<String, dynamic>?;
    if (eventData == null) return const SizedBox.shrink();

    // Safely parse date, as it's a special case, not just a string display
    final eventDateString = eventData['dateTime'] as String?;
    String displayDate = "TBD";
    if (eventDateString != null) {
      final parsedDate = DateTime.tryParse(eventDateString);
      if (parsedDate != null) {
        // Reformat it nicely (you can customize this format)
        displayDate = "${parsedDate.month}/${parsedDate.day}/${parsedDate.year} at ${parsedDate.hour}:${parsedDate.minute.toString().padLeft(2, '0')}";
      } else {
        displayDate = eventDateString; // Show the original string if parsing fails
      }
    }

    return Column(
      children: [
        _buildInfoRow(
          icon: 'event',
          title: "Date & Time",
          value: displayDate, // Pass the formatted, safe string
        ),
        SizedBox(height: 1.5.h),
        _buildInfoRow(
          icon: 'place',
          title: "Venue",
          value: eventData["venue"], // No cast
        ),
        SizedBox(height: 1.5.h),
        _buildInfoRow(
          icon: 'attach_money',
          title: "Price",
          value: eventData["price"], // No cast
          fallback: "Free",
        ),
        SizedBox(height: 2.h),
        // ... (button code remains the same) ...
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
          value: eduData["source"], // No cast
        ),
        SizedBox(height: 1.5.h),
        _buildInfoRow(
          icon: 'verified',
          title: "Credibility",
          value: eduData["credibility"], // No cast
        ),
        SizedBox(height: 1.5.h),
        _buildInfoRow(
          icon: 'schedule',
          title: "Reading Time",
          value: eduData["readingTime"], // No cast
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
    required dynamic value, // Now accepts any type
    String fallback = "Not available",
  }) {
    String displayValue = fallback;

    if (value != null) {
      if (value is List) {
        // If it's a list, join it with commas
        displayValue = value.isNotEmpty ? value.join(", ") : fallback;
      } else {
        // Otherwise, just convert it to a string
        displayValue = value.toString();
        if (displayValue.isEmpty) {
          displayValue = fallback;
        }
      }
    }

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
                displayValue, // Display the safe string
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 3, // Allow more lines for lists
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
