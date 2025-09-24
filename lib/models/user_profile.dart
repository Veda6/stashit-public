import 'update_user_request.dart';

class UserProfile {
  final String id;
  final String username;
  final String email;
  final String profilePictureUrl;
  final String phone;
  final bool locationAccess;
  final bool notificationsEnabled;
  final bool cameraAccess;
  final String firstName;
  final String lastName;
  final String country;
  final String pincode;


  UserProfile({
    required this.id,
    required this.username,
    required this.email,
    required this.profilePictureUrl,
    required this.phone,
    required this.locationAccess,
    required this.notificationsEnabled,
    required this.cameraAccess,
    required this.firstName,
    required this.lastName,
    required this.country,
    required this.pincode,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] ?? '',
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      profilePictureUrl: json['profilePictureUrl'] ?? '',
      phone: json['phone'] ?? '',
      locationAccess: json['locationAccess'] ?? false,
      notificationsEnabled: json['notificationsEnabled'] ?? false,
      cameraAccess: json['cameraAccess'] ?? false,
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      country: json['country'] ?? '',
      pincode: json['pincode'] ?? '',
    );
  }

  UserProfile copyWith({
    String? id,
    String? username,
    String? email,
    String? profilePictureUrl,
    String? phone,
    bool? locationAccess,
    bool? notificationsEnabled,
    bool? cameraAccess,
    String? firstName,
    String? lastName,
    String? country,
    String? pincode,
  }) {
    return UserProfile(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      phone: phone ?? this.phone,
      locationAccess: locationAccess ?? this.locationAccess,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      cameraAccess: cameraAccess ?? this.cameraAccess,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      country: country ?? this.country,
      pincode: pincode ?? this.pincode,
    );
  }

  UpdateUserRequest toUpdateUserRequest() {
    return UpdateUserRequest(
      profilePictureUrl: profilePictureUrl.isNotEmpty ? profilePictureUrl : null,
      phone: phone.isNotEmpty ? phone : null,
      locationAccess: locationAccess,
      notificationsEnabled: notificationsEnabled,
      cameraAccess: cameraAccess,
      firstName: firstName.isNotEmpty ? firstName : null,
      lastName: lastName.isNotEmpty ? lastName : null,
      country: country.isNotEmpty ? country : null,
      pincode: pincode.isNotEmpty ? pincode : null,
      // notificationPreferences: ... // add if needed
    );
  }
}
