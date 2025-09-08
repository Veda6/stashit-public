class NotificationPreferences {
  // Define fields based on your NotificationPreferences model in Java
  // Example:
  final bool enableNotifications;
  final List<String> keywordAlerts;

  NotificationPreferences({
    required this.enableNotifications,
    required this.keywordAlerts,
  });

  Map<String, dynamic> toJson() {
    return {
      'enableNotifications': enableNotifications,
      'keywordAlerts': keywordAlerts,
    };
  }

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      enableNotifications: json['enableNotifications'] ?? true,
      keywordAlerts: List<String>.from(json['keywordAlerts'] ?? []),
    );
  }
}
