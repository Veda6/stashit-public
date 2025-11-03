import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../data/profile_mock_data.dart';
import '../../../widgets/custom_icon_widget.dart';
import '../../../models/user_profile.dart';

class PrivacyPermissionsSectionWidget extends StatelessWidget {
  final UserProfile userProfile;

  const PrivacyPermissionsSectionWidget({Key? key, required this.userProfile}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Example: Use userProfile fields for permission status
    final permissions = {
      "Location Access": {
        "icon": "location_on",
        "status": userProfile.locationAccess ? "Enabled" : "Disabled",
        "color": userProfile.locationAccess ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.error,
        "handler": () => _handleLocationPermission(context),
      },
      "Notifications": {
        "icon": "notifications",
        "status": userProfile.notificationsEnabled ? "Enabled" : "Disabled",
        "color": userProfile.notificationsEnabled ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.error,
        "handler": () => _handleNotificationPermission(context),
      },
      // "Camera Access": {
      //   "icon": "photo_camera",
      //   "status": userProfile.cameraAccess ? "Enabled" : "Disabled",
      //   "color": userProfile.cameraAccess
      //       ? Theme.of(context).colorScheme.primary
      //       : Theme.of(context).colorScheme.error,
      //   "handler": () => _handleCameraPermission(context),
      // },
    };

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Text(
              'Privacy & Permissions',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          ...permissions.entries.map((entry) => Column(
                children: [
                  _buildPermissionItem(
                    context,
                    entry.key,
                    entry.value["icon"] as String,
                    entry.value["status"] as String,
                    entry.value["color"] as Color,
                    entry.value["handler"] as VoidCallback,
                  ),
                  _buildDivider(),
                ],
              )),
          _buildPrivacyItem(
            context,
            'Privacy Policy',
            'privacy_tip',
            () => _handlePrivacyPolicy(context),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionItem(
    BuildContext context,
    String title,
    String iconName,
    String status,
    Color statusColor,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: iconName,
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    status,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
            ),
            CustomIconWidget(
              iconName: 'chevron_right',
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrivacyItem(
    BuildContext context,
    String title,
    String iconName,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: iconName,
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            CustomIconWidget(
              iconName: 'chevron_right',
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: const Divider(height: 1),
    );
  }

  void _handleLocationPermission(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Permission'),
        content: const Text(
          'Location access is currently enabled. You can change this in your device settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Opening system settings...')),
              );
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _handleNotificationPermission(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.smartNotificationsSettings);
  }

  void _handleCameraPermission(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera Permission'),
        content: const Text(
          'Camera access is currently enabled. This allows you to capture content directly in the app.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Opening system settings...')),
              );
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _handlePrivacyPolicy(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening Privacy Policy...')),
    );
  }
}
