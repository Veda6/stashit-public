import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/advanced_options_section.dart';
import './widgets/category_preferences_section.dart';
import './widgets/do_not_disturb_section.dart';
import './widgets/location_alerts_section.dart';
import './widgets/notification_preview_section.dart';
import './widgets/permission_status_section.dart';
import './widgets/time_based_section.dart';

class SmartNotificationsSettings extends StatefulWidget {
  const SmartNotificationsSettings({super.key});

  @override
  State<SmartNotificationsSettings> createState() =>
      _SmartNotificationsSettingsState();
}

class _SmartNotificationsSettingsState
    extends State<SmartNotificationsSettings> {
  // Location-based settings
  bool _isLocationEnabled = true;
  double _geoFenceRadius = 2.0;
  bool _travelProximityAlerts = true;
  bool _foodNearbyAlerts = true;
  bool _eventVenueAlerts = true;

  // Time-based settings
  bool _morningDigest = true;
  TimeOfDay _morningDigestTime = const TimeOfDay(hour: 8, minute: 0);
  bool _weekendSuggestions = true;
  bool _eventReminders = true;
  List<String> _reminderTimes = ['1 hour before', '1 day before'];

  // Category preferences
  Map<String, bool> _categoryToggles = {
    'Travel': true,
    'Food': true,
    'Events': true,
    'Education': true,
    'Miscellaneous': false,
  };

  Map<String, String> _categoryFrequencies = {
    'Travel': 'Daily Digest',
    'Food': 'Immediate',
    'Events': 'Immediate',
    'Education': 'Daily Digest',
    'Miscellaneous': 'Weekly Summary',
  };

  // Do Not Disturb settings
  bool _respectSystemDnd = true;
  bool _customQuietHours = false;
  TimeOfDay _quietStartTime = const TimeOfDay(hour: 22, minute: 0);
  TimeOfDay _quietEndTime = const TimeOfDay(hour: 7, minute: 0);

  // Permission status
  bool _hasLocationPermission = false;
  bool _hasNotificationPermission = true;

  // Advanced options
  bool _groupNotifications = true;
  String _selectedSound = 'Default';
  bool _vibrationEnabled = true;

  bool _hasUnsavedChanges = false;

  @override
  Widget build(BuildContext context) {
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
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          SizedBox(height: 1.h),

          // Permission Status Section
          PermissionStatusSection(
            hasLocationPermission: _hasLocationPermission,
            hasNotificationPermission: _hasNotificationPermission,
            onRequestLocationPermission: _requestLocationPermission,
            onRequestNotificationPermission: _requestNotificationPermission,
          ),

          // Location-Based Alerts Section
          LocationAlertsSection(
            isLocationEnabled: _isLocationEnabled,
            geoFenceRadius: _geoFenceRadius,
            travelProximityAlerts: _travelProximityAlerts,
            foodNearbyAlerts: _foodNearbyAlerts,
            eventVenueAlerts: _eventVenueAlerts,
            onLocationToggle: (value) =>
                _updateSetting(() => _isLocationEnabled = value),
            onRadiusChange: (value) =>
                _updateSetting(() => _geoFenceRadius = value),
            onTravelToggle: (value) =>
                _updateSetting(() => _travelProximityAlerts = value),
            onFoodToggle: (value) =>
                _updateSetting(() => _foodNearbyAlerts = value),
            onEventToggle: (value) =>
                _updateSetting(() => _eventVenueAlerts = value),
          ),

          // Time-Based Notifications Section
          TimeBasedSection(
            morningDigest: _morningDigest,
            morningDigestTime: _morningDigestTime,
            weekendSuggestions: _weekendSuggestions,
            eventReminders: _eventReminders,
            reminderTimes: _reminderTimes,
            onMorningDigestToggle: (value) =>
                _updateSetting(() => _morningDigest = value),
            onMorningTimeChange: (time) =>
                _updateSetting(() => _morningDigestTime = time),
            onWeekendToggle: (value) =>
                _updateSetting(() => _weekendSuggestions = value),
            onEventRemindersToggle: (value) =>
                _updateSetting(() => _eventReminders = value),
            onReminderTimesChange: (times) =>
                _updateSetting(() => _reminderTimes = times),
          ),

          // Category Preferences Section
          // CategoryPreferencesSection(
          //   categoryToggles: _categoryToggles,
          //   categoryFrequencies: _categoryFrequencies,
          //   onCategoryToggle: (category, value) =>
          //       _updateSetting(() => _categoryToggles[category] = value),
          //   onFrequencyChange: (category, frequency) => _updateSetting(
          //       () => _categoryFrequencies[category] = frequency),
          // ),

          // Do Not Disturb Section
          DoNotDisturbSection(
            respectSystemDnd: _respectSystemDnd,
            customQuietHours: _customQuietHours,
            quietStartTime: _quietStartTime,
            quietEndTime: _quietEndTime,
            onSystemDndToggle: (value) =>
                _updateSetting(() => _respectSystemDnd = value),
            onQuietHoursToggle: (value) =>
                _updateSetting(() => _customQuietHours = value),
            onQuietStartChange: (time) =>
                _updateSetting(() => _quietStartTime = time),
            onQuietEndChange: (time) =>
                _updateSetting(() => _quietEndTime = time),
          ),

          // Notification Preview Section
          // NotificationPreviewSection(
          //   categoryToggles: _categoryToggles,
          //   categoryFrequencies: _categoryFrequencies,
          //   isLocationEnabled: _isLocationEnabled,
          //   morningDigest: _morningDigest,
          // ),

          // Advanced Options Section
          AdvancedOptionsSection(
            groupNotifications: _groupNotifications,
            selectedSound: _selectedSound,
            vibrationEnabled: _vibrationEnabled,
            onGroupingToggle: (value) =>
                _updateSetting(() => _groupNotifications = value),
            onSoundChange: (sound) =>
                _updateSetting(() => _selectedSound = sound),
            onVibrationToggle: (value) =>
                _updateSetting(() => _vibrationEnabled = value),
            onResetToDefaults: _resetToDefaults,
          ),

          SizedBox(height: 4.h),
        ],
      ),
    );
  }

  void _updateSetting(VoidCallback updateFunction) {
    setState(() {
      updateFunction();
      _hasUnsavedChanges = true;
    });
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

  void _saveSettings() {
    // Simulate saving settings
    setState(() {
      _hasUnsavedChanges = false;
    });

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
  }

  void _requestLocationPermission() {
    // Simulate permission request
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
    // Simulate permission request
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

  void _resetToDefaults() {
    setState(() {
      // Reset location settings
      _isLocationEnabled = true;
      _geoFenceRadius = 2.0;
      _travelProximityAlerts = true;
      _foodNearbyAlerts = true;
      _eventVenueAlerts = true;

      // Reset time settings
      _morningDigest = true;
      _morningDigestTime = const TimeOfDay(hour: 8, minute: 0);
      _weekendSuggestions = true;
      _eventReminders = true;
      _reminderTimes = ['1 hour before', '1 day before'];

      // Reset category preferences
      _categoryToggles = {
        'Travel': true,
        'Food': true,
        'Events': true,
        'Education': true,
        'Miscellaneous': false,
      };

      _categoryFrequencies = {
        'Travel': 'Daily Digest',
        'Food': 'Immediate',
        'Events': 'Immediate',
        'Education': 'Daily Digest',
        'Miscellaneous': 'Weekly Summary',
      };

      // Reset DND settings
      _respectSystemDnd = true;
      _customQuietHours = false;
      _quietStartTime = const TimeOfDay(hour: 22, minute: 0);
      _quietEndTime = const TimeOfDay(hour: 7, minute: 0);

      // Reset advanced options
      _groupNotifications = true;
      _selectedSound = 'Default';
      _vibrationEnabled = true;

      _hasUnsavedChanges = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'refresh',
              color: AppTheme.getSuccessColor(
                  Theme.of(context).brightness == Brightness.light),
              size: 20,
            ),
            SizedBox(width: 2.w),
            Text(
              'Settings reset to defaults',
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
