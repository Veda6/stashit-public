import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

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


class SmartNotificationsSettings extends StatefulWidget {
  const SmartNotificationsSettings({super.key});

  @override
  State<SmartNotificationsSettings> createState() =>
      _SmartNotificationsSettingsState();
}

class _SmartNotificationsSettingsState
    extends State<SmartNotificationsSettings> {
  NotificationPreferences? _notificationPrefs;
  bool _hasLocationPermission = false;
  bool _hasNotificationPermission = true;
  bool _hasUnsavedChanges = false;

  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _loadUserPreferences();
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
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      leading: IconButton(
        onPressed: () => _handleBackPress(),
        icon: CustomIconWidget(
          iconName: 'arrow_back',
          color: Theme.of(context).colorScheme.onSurface,
          size: 24,
        ),
      ),
      title: Text(
        'Smart Notifications',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        TextButton(
          onPressed: _hasUnsavedChanges ? _saveSettings : null,
          child: Text(
            'Save',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: _hasUnsavedChanges
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.4),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        SizedBox(width: 2.w),
      ],
    );
  }

  Widget _buildBody() {
    final prefs = _notificationPrefs!;
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          SizedBox(height: 1.h),

          PermissionStatusSection(
            hasLocationPermission: _hasLocationPermission,
            hasNotificationPermission: _hasNotificationPermission,
            onRequestLocationPermission: _requestLocationPermission,
            onRequestNotificationPermission: _requestNotificationPermission,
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

          // CategoryPreferencesSection and NotificationPreviewSection can be added similarly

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

          // AdvancedOptionsSection(
          //   groupNotifications: prefs.groupNotifications,
          //   selectedSound: prefs.sound,
          //   vibrationEnabled: prefs.vibration,
          //   onGroupingToggle: (value) {
          //     setState(() {
          //       prefs.groupNotifications = value;
          //       _hasUnsavedChanges = true;
          //     });
          //   },
          //   onSoundChange: (sound) {
          //     setState(() {
          //       prefs.sound = sound;
          //       _hasUnsavedChanges = true;
          //     });
          //   },
          //   onVibrationToggle: (value) {
          //     setState(() {
          //       prefs.vibration = value;
          //       _hasUnsavedChanges = true;
          //     });
          //   },
          //   onResetToDefaults: _resetToDefaults,
          // ),

          // SizedBox(height: 4.h),
        ],
      ),
    );
  }

  void _handleBackPress() {
    if (_hasUnsavedChanges) {
      _showUnsavedChangesDialog();
    } else {
      Navigator.pop(context);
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
                color: AppTheme.getWarningColor(
                    Theme.of(context).brightness == Brightness.light),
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
                Navigator.pop(context);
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
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _saveSettings();
                Navigator.pop(context);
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
      // You must get the current user fields to fill the UpdateUserRequest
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

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              CustomIconWidget(
                iconName: 'check_circle',
                color: AppTheme.getSuccessColor(
                    Theme.of(context).brightness == Brightness.light),
                size: 20,
              ),
              SizedBox(width: 2.w),
              Text(
                'Settings saved successfully',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onInverseSurface,
                ),
              ),
            ],
          ),
          backgroundColor: Theme.of(context).colorScheme.inverseSurface,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(4.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save preferences: $e')),
      );
    }
  }


  void _resetToDefaults() {
    setState(() {
      // Reset all preferences to default values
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
  void _requestLocationPermission() {
    setState(() {
      _hasLocationPermission = true;
      _hasUnsavedChanges = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'location_on',
              color: AppTheme.getSuccessColor(
                  Theme.of(context).brightness == Brightness.light),
              size: 20,
            ),
            SizedBox(width: 2.w),
            Text(
              'Location permission granted',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onInverseSurface,
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.inverseSurface,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(4.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  void _requestNotificationPermission() {
    setState(() {
      _hasNotificationPermission = true;
      _hasUnsavedChanges = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'notifications',
              color: AppTheme.getSuccessColor(
                  Theme.of(context).brightness == Brightness.light),
              size: 20,
            ),
            SizedBox(width: 2.w),
            Text(
              'Notification permission granted',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onInverseSurface,
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.inverseSurface,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(4.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
