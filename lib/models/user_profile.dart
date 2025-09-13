class UserProfile {
  final String id;
  final String username;
  final String email;
  final String profilePictureUrl;
  final String phone;
  final bool locationAccess;
  final bool notificationsEnabled;
  final bool cameraAccess;

  UserProfile({
    required this.id,
    required this.username,
    required this.email,
    required this.profilePictureUrl,
    required this.phone,
    required this.locationAccess,
    required this.notificationsEnabled,
    required this.cameraAccess,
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
    );
  }
}
