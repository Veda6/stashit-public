import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:saveitai/models/user_profile.dart';
import 'package:saveitai/services/api_service.dart';

import '../core/app_export.dart';

class CommonHeaderWidget extends StatefulWidget {
  final String title;
  final VoidCallback? onSearchTap;
  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;
  final bool showBackButton;
  final VoidCallback? onBackTap;
  final bool showSearchButton;
  final bool showProfileButton;
  final bool showNotificationsButton;
  final String notificationsIcon;

  const CommonHeaderWidget({
    Key? key,
    required this.title,
    this.onSearchTap,
    this.onNotificationsTap,
    this.onProfileTap,
    this.showBackButton = false,
    this.onBackTap,
    this.showSearchButton = true,
    this.showProfileButton = true,
    this.showNotificationsButton = true,
    this.notificationsIcon = 'settings',
  }) : super(key: key);

  @override
  State<CommonHeaderWidget> createState() => _CommonHeaderWidgetState();
}

class _CommonHeaderWidgetState extends State<CommonHeaderWidget> {
  final ApiService _apiService = ApiService();
  UserProfile? _userProfile;

  @override
  void initState() {
    super.initState();
    _fetchUserProfile();
  }

  Future<void> _fetchUserProfile() async {
    try {
      final userJson = await _apiService.getCurrentUser();
      if (mounted) {
        setState(() {
          _userProfile = UserProfile.fromJson(userJson);
        });
      }
    } catch (e) {
      // Silently fail - user profile is optional for display
      print('Failed to fetch user profile: $e');
    }
  }

  void _navigateToSearch() {
    if (widget.onSearchTap != null) {
      widget.onSearchTap!();
    } else {
      Navigator.pushNamed(context, AppRoutes.searchAndFilter);
    }
  }

  void _navigateToNotifications() {
    if (widget.onNotificationsTap != null) {
      widget.onNotificationsTap!();
    } else {
      Navigator.pushNamed(context, AppRoutes.smartNotificationsSettings);
    }
  }

  void _navigateToProfile() {
    if (widget.onProfileTap != null) {
      widget.onProfileTap!();
    } else {
      Navigator.pushNamed(context, AppRoutes.profileAndSettings);
    }
  }

  void _handleBack() {
    if (widget.onBackTap != null) {
      widget.onBackTap!();
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.homeFeed);
    }
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: AppTheme.lightTheme.colorScheme.primaryContainer,
      child: Center(
        child: CustomIconWidget(
          iconName: 'person',
          color: AppTheme.lightTheme.colorScheme.primary,
          size: 20,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          // Back button or App Logo
          if (widget.showBackButton)
            GestureDetector(
              onTap: _handleBack,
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
            )
          else
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  'assets/icons/1024_transperant.png',
                  fit: BoxFit.contain,
                ),
              ),
            ),
          SizedBox(width: 1.w),
          Text(
            widget.title,
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          const Spacer(),
          // Search button (conditionally shown)
          if (widget.showSearchButton) ...[
            GestureDetector(
              onTap: _navigateToSearch,
              child: Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.getBorderColor(true),
                    width: 1,
                  ),
                ),
                child: CustomIconWidget(
                  iconName: 'search',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 20,
                ),
              ),
            ),
            SizedBox(width: 2.w),
          ],
          // Notifications button (conditionally shown)
          if (widget.showNotificationsButton) ...[
            GestureDetector(
              onTap: _navigateToNotifications,
              child: Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppTheme.getBorderColor(true),
                    width: 1,
                  ),
                ),
                child: Stack(
                  children: [
                    CustomIconWidget(
                      iconName: widget.notificationsIcon,
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      size: 20,
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 2.w,
                        height: 2.w,
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          // Profile avatar (conditionally shown)
          if (widget.showProfileButton) ...[
            SizedBox(width: 2.w),
            GestureDetector(
              onTap: _navigateToProfile,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: _userProfile?.profilePictureUrl != null && _userProfile!.profilePictureUrl.isNotEmpty
                      ? Image.network(
                          _userProfile!.profilePictureUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _buildDefaultAvatar();
                          },
                        )
                      : _buildDefaultAvatar(),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
