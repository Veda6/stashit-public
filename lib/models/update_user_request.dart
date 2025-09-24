
import 'notification_preferences.dart';

class UpdateUserRequest {
  final String? profilePictureUrl;
  final String? phone;
  final bool? locationAccess;
  final bool? notificationsEnabled;
  final bool? cameraAccess;
  final String? firstName;
  final String? lastName;
  final String? country;
  final String? pincode;
  final NotificationPreferences? notificationPreferences;

  UpdateUserRequest({
    this.profilePictureUrl,
    this.phone,
    this.locationAccess,
    this.notificationsEnabled,
    this.cameraAccess,
    this.firstName,
    this.lastName,
    this.country,
    this.pincode,
    this.notificationPreferences,
  });

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{};
    if (profilePictureUrl != null) data['profilePictureUrl'] = profilePictureUrl;
    if (phone != null) data['phone'] = phone;
    if (locationAccess != null) data['locationAccess'] = locationAccess;
    if (notificationsEnabled != null) data['notificationsEnabled'] = notificationsEnabled;
    if (cameraAccess != null) data['cameraAccess'] = cameraAccess;
    if (firstName != null) data['firstName'] = firstName;
    if (lastName != null) data['lastName'] = lastName;
    if (country != null) data['country'] = country;
    if (pincode != null) data['pincode'] = pincode;
    if (notificationPreferences != null) {
      data['notificationPreferences'] = notificationPreferences!.toJson();
    }
    return data;
  }
}
