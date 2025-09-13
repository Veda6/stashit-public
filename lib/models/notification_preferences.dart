// lib/models/notification_preferences.dart
class NotificationPreferences {
  bool locationBasedAlerts;
  LocationBasedAlertPreferences locationBasedAlertPreferences;
  TimeBasedNotificationPreferences timeBasedNotificationPreferences;
  DoNotDisturbPreferences doNotDisturbPreferences;
  bool groupNotifications;
  String sound;
  bool vibration;

  NotificationPreferences({
    required this.locationBasedAlerts,
    required this.locationBasedAlertPreferences,
    required this.timeBasedNotificationPreferences,
    required this.doNotDisturbPreferences,
    required this.groupNotifications,
    required this.sound,
    required this.vibration,
  });

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      locationBasedAlerts: json['locationBasedAlerts'] ?? false,
      locationBasedAlertPreferences: LocationBasedAlertPreferences.fromJson(json['locationBasedAlertPreferences'] ?? {}),
      timeBasedNotificationPreferences: TimeBasedNotificationPreferences.fromJson(json['timeBasedNotificationPreferences'] ?? {}),
      doNotDisturbPreferences: DoNotDisturbPreferences.fromJson(json['doNotDisturbPreferences'] ?? {}),
      groupNotifications: json['groupNotifications'] ?? false,
      sound: json['sound'] ?? '',
      vibration: json['vibration'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'locationBasedAlerts': locationBasedAlerts,
      'locationBasedAlertPreferences': locationBasedAlertPreferences.toJson(),
      'timeBasedNotificationPreferences': timeBasedNotificationPreferences.toJson(),
      'doNotDisturbPreferences': doNotDisturbPreferences.toJson(),
      'groupNotifications': groupNotifications,
      'sound': sound,
      'vibration': vibration,
    };
  }
}

class LocationBasedAlertPreferences {
  double geoFenceRadiusKm;
  bool travelProximity;
  bool foodRecommendations;
  bool eventReminders;

  LocationBasedAlertPreferences({
    required this.geoFenceRadiusKm,
    required this.travelProximity,
    required this.foodRecommendations,
    required this.eventReminders,
  });

  factory LocationBasedAlertPreferences.fromJson(Map<String, dynamic> json) {
    return LocationBasedAlertPreferences(
      geoFenceRadiusKm: (json['geoFenceRadiusKm'] ?? 1.0).toDouble(),
      travelProximity: json['travelProximity'] ?? false,
      foodRecommendations: json['foodRecommendations'] ?? false,
      eventReminders: json['eventReminders'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'geoFenceRadiusKm': geoFenceRadiusKm,
      'travelProximity': travelProximity,
      'foodRecommendations': foodRecommendations,
      'eventReminders': eventReminders,
    };
  }
}

class TimeBasedNotificationPreferences {
  bool morningDigest;
  String morningDigestTime;
  bool weekendSuggestions;
  bool eventReminders;
  List<String> reminderTimes;

  TimeBasedNotificationPreferences({
    required this.morningDigest,
    required this.morningDigestTime,
    required this.weekendSuggestions,
    required this.eventReminders,
    required this.reminderTimes,
  });

  factory TimeBasedNotificationPreferences.fromJson(Map<String, dynamic> json) {
    return TimeBasedNotificationPreferences(
      morningDigest: json['morningDigest'] ?? false,
      morningDigestTime: json['morningDigestTime'] ?? '08:00',
      weekendSuggestions: json['weekendSuggestions'] ?? false,
      eventReminders: json['eventReminders'] ?? false,
      reminderTimes: List<String>.from(json['reminderTimes'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'morningDigest': morningDigest,
      'morningDigestTime': morningDigestTime,
      'weekendSuggestions': weekendSuggestions,
      'eventReminders': eventReminders,
      'reminderTimes': reminderTimes,
    };
  }
}

class DoNotDisturbPreferences {
  bool respectSystemDnd;
  bool customQuietHours;
  String quietStart;
  String quietEnd;

  DoNotDisturbPreferences({
    required this.respectSystemDnd,
    required this.customQuietHours,
    required this.quietStart,
    required this.quietEnd,
  });

  factory DoNotDisturbPreferences.fromJson(Map<String, dynamic> json) {
    return DoNotDisturbPreferences(
      respectSystemDnd: json['respectSystemDnd'] ?? false,
      customQuietHours: json['customQuietHours'] ?? false,
      quietStart: json['quietStart'] ?? '22:00',
      quietEnd: json['quietEnd'] ?? '07:00',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'respectSystemDnd': respectSystemDnd,
      'customQuietHours': customQuietHours,
      'quietStart': quietStart,
      'quietEnd': quietEnd,
    };
  }
}
