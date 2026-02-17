import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../core/app_export.dart';
import '../../services/api_service.dart';
import '../../models/notification_preferences.dart';

import './widgets/advanced_options_section.dart';
import './widgets/category_preferences_section.dart';
import './widgets/do_not_disturb_section.dart';
import './widgets/location_alerts_section.dart';
import './widgets/notification_preview_section.dart';
import './widgets/permission_status_section.dart';
import './widgets/time_based_section.dart';
import '../../models/update_user_request.dart';
import '../../widgets/snackbar_helper.dart';

class SmartNotificationsSettings extends StatefulWidget {
  const SmartNotificationsSettings({super.key});

  @override
  State<SmartNotificationsSettings> createState() => _SmartNotificationsSettingsState();
}

class _SmartNotificationsSettingsState extends State<SmartNotificationsSettings> {
  NotificationPreferences? _notificationPrefs;
  bool _hasLocationPermission = false;
  bool _hasNotificationPermission = false;
  bool _hasUnsavedChanges = false;

  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _loadUserPreferences();
    _checkPermissions();
  }

  // Check both location and notification permissions
  Future<void> _checkPermissions() async {
    final locationStatus = await Permission.location.status;
    final notificationStatus = await Permission.notification.status;

    setState(() {
      _hasLocationPermission = locationStatus.isGranted;
      _hasNotificationPermission = notificationStatus.isGranted;
    });
  }

  Future<void> _loadUserPreferences() async {
    try {
      final userJson = await _apiService.getCurrentUser();
      setState(() {
        _notificationPrefs = NotificationPreferences.fromJson(userJson['notificationPreferences']);
      });
    } catch (e) {
      // Optionally show error
    }
  }

  TimeOfDay _parseTimeOfDay(String? timeString) {
    if (timeString == null || timeString.isEmpty) {
      return const TimeOfDay(hour: 8, minute: 0);
    }
    final parts = timeString.split(':');
    if (parts.length == 2) {
      final hour = int.tryParse(parts[0]) ?? 8;
      final minute = int.tryParse(parts[1]) ?? 0;
      return TimeOfDay(hour: hour, minute: minute);
    }
    return const TimeOfDay(hour: 8, minute: 0);
  }

  @override
  Widget build(BuildContext context) {
    if (_notificationPrefs == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.scaffoldBackgroundColor,
        border: Border(
          bottom: BorderSide(
            color: AppTheme.getBorderColor(true),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () => _handleBackPress(),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                // color: AppTheme.lightTheme.colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                // border: Border.all(
                //   color: AppTheme.getBorderColor(true),
                //   width: 1,
                // ),
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: 'arrow_back',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 24,
                ),
              ),
            ),
          ),
          SizedBox(width: 1.w),
          // Title
          Expanded(
            child: Text(
              'Notifications',
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
            ),
          ),
          // Save button
          TextButton(
            onPressed: _hasUnsavedChanges ? _saveSettings : null,
            child: Text(
              'Save',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: _hasUnsavedChanges ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    final prefs = _notificationPrefs!;
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          SizedBox(height: 1.h),

          // Pass permission status and handlers to PermissionStatusSection
          PermissionStatusSection(
            hasLocationPermission: _hasLocationPermission,
            hasNotificationPermission: _hasNotificationPermission,
            onRequestLocationPermission: _handleLocationPermission,
            onRequestNotificationPermission: _handleNotificationPermission,
          ),

          LocationAlertsSection(
            isLocationEnabled: prefs.locationBasedAlerts,
            geoFenceRadius: prefs.locationBasedAlertPreferences.geoFenceRadiusKm,
            travelProximityAlerts: prefs.locationBasedAlertPreferences.travelProximity,
            foodNearbyAlerts: prefs.locationBasedAlertPreferences.foodRecommendations,
            eventVenueAlerts: prefs.locationBasedAlertPreferences.eventReminders,
            onLocationToggle: (value) {
              setState(() {
                prefs.locationBasedAlerts = value;
                _hasUnsavedChanges = true;
              });
            },
            onRadiusChange: (value) {
              setState(() {
                prefs.locationBasedAlertPreferences.geoFenceRadiusKm = value;
                _hasUnsavedChanges = true;
              });
            },
            onTravelToggle: (value) {
              setState(() {
                prefs.locationBasedAlertPreferences.travelProximity = value;
                _hasUnsavedChanges = true;
              });
            },
            onFoodToggle: (value) {
              setState(() {
                prefs.locationBasedAlertPreferences.foodRecommendations = value;
                _hasUnsavedChanges = true;
              });
            },
            onEventToggle: (value) {
              setState(() {
                prefs.locationBasedAlertPreferences.eventReminders = value;
                _hasUnsavedChanges = true;
              });
            },
          ),

          TimeBasedSection(
            morningDigest: prefs.timeBasedNotificationPreferences.morningDigest,
            morningDigestTime: _parseTimeOfDay(prefs.timeBasedNotificationPreferences.morningDigestTime),
            weekendSuggestions: prefs.timeBasedNotificationPreferences.weekendSuggestions,
            eventReminders: prefs.timeBasedNotificationPreferences.eventReminders,
            reminderTimes: prefs.timeBasedNotificationPreferences.reminderTimes,
            onMorningDigestToggle: (value) {
              setState(() {
                prefs.timeBasedNotificationPreferences.morningDigest = value;
                _hasUnsavedChanges = true;
              });
            },
            onMorningTimeChange: (time) {
              setState(() {
                prefs.timeBasedNotificationPreferences.morningDigestTime = '${time.hour}:${time.minute}';
                _hasUnsavedChanges = true;
              });
            },
            onWeekendToggle: (value) {
              setState(() {
                prefs.timeBasedNotificationPreferences.weekendSuggestions = value;
                _hasUnsavedChanges = true;
              });
            },
            onEventRemindersToggle: (value) {
              setState(() {
                prefs.timeBasedNotificationPreferences.eventReminders = value;
                _hasUnsavedChanges = true;
              });
            },
            onReminderTimesChange: (times) {
              setState(() {
                prefs.timeBasedNotificationPreferences.reminderTimes = times;
                _hasUnsavedChanges = true;
              });
            },
          ),

          DoNotDisturbSection(
            respectSystemDnd: prefs.doNotDisturbPreferences.respectSystemDnd,
            customQuietHours: prefs.doNotDisturbPreferences.customQuietHours,
            quietStartTime: _parseTimeOfDay(prefs.doNotDisturbPreferences.quietStart),
            quietEndTime: _parseTimeOfDay(prefs.doNotDisturbPreferences.quietEnd),
            onSystemDndToggle: (value) {
              setState(() {
                prefs.doNotDisturbPreferences.respectSystemDnd = value;
                _hasUnsavedChanges = true;
              });
            },
            onQuietHoursToggle: (value) {
              setState(() {
                prefs.doNotDisturbPreferences.customQuietHours = value;
                _hasUnsavedChanges = true;
              });
            },
            onQuietStartChange: (time) {
              setState(() {
                prefs.doNotDisturbPreferences.quietStart = '${time.hour}:${time.minute}';
                _hasUnsavedChanges = true;
              });
            },
            onQuietEndChange: (time) {
              setState(() {
                prefs.doNotDisturbPreferences.quietEnd = '${time.hour}:${time.minute}';
                _hasUnsavedChanges = true;
              });
            },
          ),
        ],
      ),
    );
  }

  void _handleBackPress() {
    if (_hasUnsavedChanges) {
      _showUnsavedChangesDialog();
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.homeFeed);
    }
  }

  void _showUnsavedChangesDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              CustomIconWidget(
                iconName: 'warning',
                color: AppTheme.getWarningColor(Theme.of(context).brightness == Brightness.light),
                size: 24,
              ),
              SizedBox(width: 2.w),
              Text(
                'Unsaved Changes',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          content: Text(
            'You have unsaved changes. Do you want to save them before leaving?',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.pushReplacementNamed(context, AppRoutes.homeFeed);
              },
              child: Text(
                'Discard',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _saveSettings();
                Navigator.pushReplacementNamed(context, AppRoutes.homeFeed);
              },
              child: Text(
                'Save & Exit',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _saveSettings() async {
    if (_notificationPrefs == null) return;

    setState(() {
      _hasUnsavedChanges = false;
    });

    try {
      final userJson = await _apiService.getCurrentUser();

      final request = UpdateUserRequest(
        profilePictureUrl: userJson['profilePictureUrl'] ?? '',
        phone: userJson['phone'] ?? '',
        locationAccess: userJson['locationAccess'] ?? false,
        notificationsEnabled: userJson['notificationsEnabled'] ?? true,
        cameraAccess: userJson['cameraAccess'] ?? false,
        firstName: userJson['firstName'] ?? '',
        lastName: userJson['lastName'] ?? '',
        country: userJson['country'] ?? '',
        pincode: userJson['pincode'] ?? '',
        notificationPreferences: _notificationPrefs,
      );

      await _apiService.updateUser(request);

      showSuccessSnackBar(context, 'Saved', 'Settings saved successfully');
    } catch (e) {
      showErrorSnackBar(context, 'Failed', 'Failed to save preferences: $e');
    }
  }

  void _resetToDefaults() {
    setState(() {
      _notificationPrefs = NotificationPreferences(
        locationBasedAlerts: false,
        locationBasedAlertPreferences: LocationBasedAlertPreferences(
          geoFenceRadiusKm: 1.0,
          travelProximity: false,
          foodRecommendations: false,
          eventReminders: false,
        ),
        timeBasedNotificationPreferences: TimeBasedNotificationPreferences(
          morningDigest: false,
          morningDigestTime: '8:00',
          weekendSuggestions: false,
          eventReminders: false,
          reminderTimes: [],
        ),
        doNotDisturbPreferences: DoNotDisturbPreferences(
          respectSystemDnd: false,
          customQuietHours: false,
          quietStart: '22:00',
          quietEnd: '7:00',
        ),
        groupNotifications: false,
        sound: 'Default',
        vibration: false,
      );
      _hasUnsavedChanges = true;
    });
  }

  // Request location permission or open app settings if denied permanently
  Future<void> _handleLocationPermission() async {
    final status = await Permission.location.status;
    if (status.isGranted) {
      setState(() {
        _hasLocationPermission = true;
      });
      return;
    }
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return;
    }
    final result = await Permission.location.request();
    setState(() {
      _hasLocationPermission = result.isGranted;
    });
    if (!result.isGranted && result.isPermanentlyDenied) {
      await openAppSettings();
    }
  }

  // Request notification permission or open app settings if denied permanently
  Future<void> _handleNotificationPermission() async {
    final status = await Permission.notification.status;
    if (status.isGranted) {
      setState(() {
        _hasNotificationPermission = true;
      });
      return;
    }
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return;
    }
    final result = await Permission.notification.request();
    setState(() {
      _hasNotificationPermission = result.isGranted;
    });
    if (!result.isGranted && result.isPermanentlyDenied) {
      await openAppSettings();
    }
  }
}
