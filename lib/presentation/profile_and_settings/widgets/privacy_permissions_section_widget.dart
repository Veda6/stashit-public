import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';
import '../../../widgets/snackbar_helper.dart';
import '../../../models/user_profile.dart';

class PrivacyPermissionsSectionWidget extends StatefulWidget {
  final UserProfile userProfile;

  const PrivacyPermissionsSectionWidget({Key? key, required this.userProfile}) : super(key: key);

  @override
  State<PrivacyPermissionsSectionWidget> createState() => _PrivacyPermissionsSectionWidgetState();
}

class _PrivacyPermissionsSectionWidgetState extends State<PrivacyPermissionsSectionWidget> with WidgetsBindingObserver {
  bool _hasLocationPermission = false;
  bool _hasNotificationPermission = false;
  bool _checking = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Re-check permissions when returning to the app (user may have changed settings)
      _checkPermissions();
    }
  }

  Future<void> _checkPermissions() async {
    setState(() {
      _checking = true;
    });

    try {
      final locationStatus = await Permission.location.status;
      final notificationStatus = await Permission.notification.status;

      setState(() {
        _hasLocationPermission = locationStatus.isGranted;
        _hasNotificationPermission = notificationStatus.isGranted;
      });
    } catch (e) {
      // If permission_handler isn't available on the platform or another error occurs, fall back to userProfile
      setState(() {
        _hasLocationPermission = widget.userProfile.locationAccess;
        _hasNotificationPermission = widget.userProfile.notificationsEnabled;
      });
    } finally {
      setState(() {
        _checking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use actual device permission booleans to display status
    final permissions = {
      "Location Access": {
        "icon": "location_on",
        "status": _checking ? "Checking..." : (_hasLocationPermission ? "Enabled" : "Disabled"),
        "color": _hasLocationPermission ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.error,
        "handler": () => _handleLocationPermission(context),
      },
      "Notifications": {
        "icon": "notifications",
        "status": _checking ? "Checking..." : (_hasNotificationPermission ? "Enabled" : "Disabled"),
        "color": _hasNotificationPermission ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.error,
        "handler": () => _handleNotificationPermission(context),
      },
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

  void _handleLocationPermission(BuildContext context) async {
    // Re-check before acting
    final status = await Permission.location.status;
    if (status.isGranted) {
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
                openAppSettings();
                showInfoSnackBar(context, 'Opening', 'Opening system settings...');
              },
              child: const Text('Open Settings'),
            ),
          ],
        ),
      );
    } else if (status.isDenied || status.isPermanentlyDenied) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Location Permission'),
          content: const Text(
            'Location access is currently disabled. To enable location access, open the app settings and grant location permission.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                openAppSettings();
                showInfoSnackBar(context, 'Opening', 'Opening system settings...');
              },
              child: const Text('Open Settings'),
            ),
          ],
        ),
      );
    } else {
      // Try requesting once
      final result = await Permission.location.request();
      if (result.isGranted) {
        setState(() {
          _hasLocationPermission = true;
        });
        showSuccessSnackBar(context, 'Success', 'Location permission granted.');
      } else {
        showErrorSnackBar(context, 'Permission', 'Location permission not granted.');
      }
    }
  }

  void _handleNotificationPermission(BuildContext context) async {
    // For notifications we redirect to the smart notifications settings within the app
    Navigator.pushNamed(context, AppRoutes.smartNotificationsSettings);
    // Also re-check after returning
    _checkPermissions();
  }

  void _handlePrivacyPolicy(BuildContext context) {
    showInfoSnackBar(context, 'Opening', 'Opening Privacy Policy...');
  }
}
