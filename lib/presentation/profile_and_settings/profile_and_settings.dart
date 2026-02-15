import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:saveitai/services/auth_service.dart';

import '../../core/app_export.dart';
import '../../models/profile_stats_response.dart';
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

class _ProfileAndSettingsState extends State<ProfileAndSettings> with TickerProviderStateMixin {
  UserProfile? _userProfile;
  ProfileStatsResponse? _profileStats;
  bool _loading = true;
  final ScrollController _scrollController = ScrollController();

  // --- Added for bottom navigation ---
  late TabController _tabController;
  int _currentTabIndex = 3; // Profile tab index

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this, initialIndex: 3); // <-- Add this line
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authService = Provider.of<AuthService>(context, listen: false);
      if (!authService.isLoggedIn) {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    });
    _fetchUserProfile();
    _fetchProfileStats();
  }

  @override
  void dispose() {
    _tabController.dispose(); // Added
    super.dispose();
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
        _userProfile = updatedProfile;
      });
      await _fetchProfileStats();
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
          // CHANGED: Robust back navigation logic
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              Navigator.of(context).pushReplacementNamed(AppRoutes.homeFeed);
            }
          },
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
          controller: _scrollController, // <-- Add this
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
              PrivacyPermissionsSectionWidget(userProfile: _userProfile!),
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
      bottomNavigationBar: _buildBottomNavigation(), // <-- Added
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
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text(
          'Are you sure you want to sign out? You will need to sign in again to access your saved content.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop();
              await _performSignOut(context);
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

  Widget _buildBottomNavigation() {
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border(
            top: BorderSide(
              color: AppTheme.getBorderColor(true),
              width: 1,
            ),
          ),
        ),
        child: TabBar(
          controller: _tabController,
          onTap: (index) {
            if (_currentTabIndex == index && index == 3) {
              // Scroll to top if already on Profile
              _scrollController.animateTo(
                0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              );
              return;
            }
            setState(() => _currentTabIndex = index);
            if (index == 0) {
              Navigator.pushReplacementNamed(context, AppRoutes.homeFeed);
            } else if (index == 1) {
              Navigator.pushReplacementNamed(context, AppRoutes.favorites);
            } else if (index == 2) {
              Navigator.pushReplacementNamed(context, AppRoutes.searchAndFilter);
            } else if (index == 3) {
              // Already on profile
            }
          },
          tabs: [
            Tab(
              icon: CustomIconWidget(
                iconName: 'home',
                color: _currentTabIndex == 0 ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Home',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'favorite',
                color: _currentTabIndex == 1 ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Favorites',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'search',
                color: _currentTabIndex == 2 ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Search',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'person',
                color: _currentTabIndex == 3 ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Profile',
            ),
          ],
          labelColor: Theme.of(context).colorScheme.primary,
          unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
          indicatorColor: Theme.of(context).colorScheme.primary,
          labelStyle: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
          unselectedLabelStyle: Theme.of(context).textTheme.labelSmall,
        ),
      ),
    );
  }

  Future<void> _performSignOut(BuildContext context) async {
    await Provider.of<AuthService>(context, listen: false).logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }
}
