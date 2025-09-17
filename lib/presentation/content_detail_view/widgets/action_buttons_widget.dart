import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ActionButtonsWidget extends StatelessWidget {
  final Map<String, dynamic> contentData;
  final VoidCallback? onPrimaryAction;
  final VoidCallback? onSecondaryAction;

  const ActionButtonsWidget({
    super.key,
    required this.contentData,
    this.onPrimaryAction,
    this.onSecondaryAction,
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
    final actionButtons = _getActionButtons(category);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.2.h),
      child: Column(
        children: [
          if (actionButtons["primary"] != null)
            SizedBox(
              width: double.infinity,
              height: 6.h,
              child: ElevatedButton.icon(
                onPressed: onPrimaryAction,
                icon: CustomIconWidget(
                  iconName: actionButtons["primary"]?["icon"] as String,
                  color: Colors.white,
                  size: 20,
                ),
                label: Text(
                  actionButtons["primary"]?["label"] as String,
                  style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          if (actionButtons["secondary"] != null) ...[
            SizedBox(height: 2.h),
            SizedBox(
              width: double.infinity,
              height: 6.h,
              child: OutlinedButton.icon(
                onPressed: onSecondaryAction,
                icon: CustomIconWidget(
                  iconName: actionButtons["secondary"]?["icon"] as String,
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 20,
                ),
                label: Text(
                  actionButtons["secondary"]?["label"] as String,
                  style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    width: 2,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Map<String, Map<String, String>?> _getActionButtons(String category) {
    switch (category.toLowerCase()) {
      case 'travel':
        return {
          "primary": {
            "icon": "directions",
            "label": "Get Directions",
          },
          "secondary": {
            "icon": "bookmark",
            "label": "Save for Later",
          },
        };
      case 'food':
        return {
          "primary": {
            "icon": "restaurant",
            "label": "Make Reservation",
          },
          "secondary": {
            "icon": "call",
            "label": "Call Restaurant",
          },
        };
      case 'events':
        return {
          "primary": {
            "icon": "confirmation_number",
            "label": "Buy Tickets",
          },
          "secondary": {
            "icon": "share",
            "label": "Share Event",
          },
        };
      case 'education':
        return {
          "primary": {
            "icon": "open_in_new",
            "label": "Read Full Article",
          },
          "secondary": {
            "icon": "bookmark_add",
            "label": "Add to Reading List",
          },
        };
      default:
        return {
          "primary": {
            "icon": "open_in_new",
            "label": "Open Link",
          },
          "secondary": null,
        };
    }
  }
}
