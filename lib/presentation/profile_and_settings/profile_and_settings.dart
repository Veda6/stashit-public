import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:smartsave/services/auth_service.dart';

import '../../core/app_export.dart';
import '../../models/profile_stats_response.dart'; // Add this import
import '../../models/user_profile.dart';
import '../../services/api_service.dart';
import './widgets/about_section_widget.dart';
import './widgets/account_section_widget.dart';
import './widgets/privacy_permissions_section_widget.dart';
import './widgets/user_header_widget.dart';
import 'widgets/edit_profile_page.dart';

class ProfileAndSettings extends StatefulWidget {
  const ProfileAndSettings({super.key});

  @override
  State<ProfileAndSettings> createState() => _ProfileAndSettingsState();
}

class _ProfileAndSettingsState extends State<ProfileAndSettings> {
  UserProfile? _userProfile;
  ProfileStatsResponse? _profileStats;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authService = Provider.of<AuthService>(context, listen: false);
      if (!authService.isLoggedIn) {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    });
    _fetchUserProfile();
    _fetchProfileStats();
  }

  Future<void> _fetchUserProfile() async {
    final apiService = ApiService();
    try {
      final userJson = await apiService.getCurrentUser();
      setState(() {
        _userProfile = UserProfile.fromJson(userJson);
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _userProfile = null;
        _loading = false;
      });
    }
  }
  Future<void> _fetchProfileStats() async {
    final apiService = ApiService();
    try {
      final stats = await apiService.getProfileStats();
      setState(() {
        _profileStats = stats;
      });
    } catch (e) {
      setState(() {
        _profileStats = null;
      });
    }
  }
  Future<void> _navigateToEditProfile() async {
    final apiService = ApiService();
    final userJson = await apiService.getCurrentUser();
    final latestProfile = UserProfile.fromJson(userJson);

    final updatedProfile = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProfilePage(userProfile: latestProfile),
      ),
    );
    if (updatedProfile != null && mounted) {
      setState(() {
        _userProfile = updatedProfile; // Immediately update UI with new profile
      });
      await _fetchProfileStats(); // Optionally refresh stats if needed
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_userProfile == null) {
      return const Scaffold(
        body: Center(child: Text('Failed to load profile')),
      );
    }
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Profile & Settings',
          style: Theme.of(context).appBarTheme.titleTextStyle,
        ),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: Theme.of(context).appBarTheme.elevation,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: Theme.of(context).appBarTheme.iconTheme?.color ?? Colors.black,
            size: 24,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => _handleNotifications(context),
            icon: CustomIconWidget(
              iconName: 'notifications',
              color: Theme.of(context).appBarTheme.iconTheme?.color ?? Colors.black,
              size: 24,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UserHeaderWidget(
                userProfile: _userProfile!,
                savedItemCount: _profileStats?.savedItemCount.toString() ?? 'N/A',
                categoryCount: _profileStats?.categoryCount.toString() ?? 'N/A',
                onEditProfile: _navigateToEditProfile,
              ),
              SizedBox(height: 1.h),
              AccountSectionWidget(
                userProfile: _userProfile!,
                onProfileUpdated: _handleProfileUpdated,
              ),
              // ContentManagementSectionWidget(userProfile: _userProfile!),
              PrivacyPermissionsSectionWidget(userProfile: _userProfile!),
              // DataStorageSectionWidget(userProfile: _userProfile!),
              AboutSectionWidget(userProfile: _userProfile!),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _handleSignOut(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomIconWidget(
                        iconName: 'logout',
                        color: Colors.white,
                        size: 20,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        'Sign Out',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 4.h),
            ],
          ),
        ),
      ),
    );
  }

  void _handleProfileUpdated(UserProfile updatedProfile) {
    setState(() {
      _userProfile = updatedProfile;
    });
    _fetchProfileStats();
  }

  void _handleNotifications(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.smartNotificationsSettings);
  }

  void _handleSignOut(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text(
          'Are you sure you want to sign out? You will need to sign in again to access your saved content.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              }
              _performSignOut(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Colors.white,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }

  void _performSignOut(BuildContext context) async {
    await Provider.of<AuthService>(context, listen: false).logout();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Signing out...'),
        duration: Duration(seconds: 2),
      ),
    );
    await Future.delayed(const Duration(seconds: 2));
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
            (route) => false,
      );
    }
  }
}
