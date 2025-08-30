import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/onboarding_page_widget.dart';
import './widgets/page_indicator_widget.dart';
import './widgets/permission_request_widget.dart';

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({Key? key}) : super(key: key);

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<OnboardingFlow> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Permission states
  bool _notificationPermissionGranted = false;
  bool _locationPermissionGranted = false;
  bool _shareExtensionEnabled = false;

  final List<Map<String, dynamic>> _onboardingData = [
    {
      "title": "Share Content from Any App",
      "description":
          "Instantly save and organize content from Instagram, TikTok, YouTube, and any other app using the share menu. Never lose interesting content again.",
      "imageUrl":
          "https://images.unsplash.com/photo-1611224923853-80b023f02d71?fm=jpg&q=60&w=3000&ixlib=rb-4.0.3&ixid=M3wxMjA3fDB8MHxzZWFyY2h8Mnx8c29jaWFsJTIwbWVkaWF8ZW58MHx8MHx8fDA%3D",
    },
    {
      "title": "Smart Auto-Categorization",
      "description":
          "Our AI automatically sorts your content into Travel, Food, Events, Education, and more. Spend less time organizing, more time discovering.",
      "imageUrl":
          "https://images.pexels.com/photos/8386440/pexels-photo-8386440.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
    },
    {
      "title": "Context-Aware Notifications",
      "description":
          "Get reminded about saved restaurants when you're nearby, travel spots when planning trips, and events at the perfect time.",
      "imageUrl":
          "https://images.pixabay.com/photo/2020/06/24/19/12/cabbage-5337431_1280.jpg",
    },
  ];

  final List<Map<String, dynamic>> _permissionData = [
    {
      "title": "Smart Notifications",
      "description":
          "Get timely reminders about your saved content based on location and context",
      "iconName": "notifications",
      "key": "notification",
    },
    {
      "title": "Location Services",
      "description":
          "Receive location-based suggestions and geo-fenced reminders",
      "iconName": "location_on",
      "key": "location",
    },
    {
      "title": "Share Extension",
      "description":
          "Save content directly from any app using the system share menu",
      "iconName": "share",
      "key": "share",
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _onboardingData.length) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _skipToPermissions() {
    _pageController.animateToPage(
      _onboardingData.length,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _goToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _requestPermission(String permissionType) {
    setState(() {
      switch (permissionType) {
        case 'notification':
          _notificationPermissionGranted = true;
          break;
        case 'location':
          _locationPermissionGranted = true;
          break;
        case 'share':
          _shareExtensionEnabled = true;
          break;
      }
    });

    // Show success feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Permission granted successfully!'),
        backgroundColor: AppTheme.getSuccessColor(true),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _completeOnboarding() {
    // Navigate to home feed
    Navigator.pushReplacementNamed(context, '/home-feed');
  }

  bool get _allPermissionsGranted {
    return _notificationPermissionGranted &&
        _locationPermissionGranted &&
        _shareExtensionEnabled;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Main content
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) {
                  setState(() {
                    _currentPage = page;
                  });
                },
                children: [
                  // Onboarding pages
                  ...(_onboardingData.asMap().entries.map((entry) {
                    final index = entry.key;
                    final data = entry.value;
                    return OnboardingPageWidget(
                      title: data["title"] as String,
                      description: data["description"] as String,
                      imageUrl: data["imageUrl"] as String,
                      onNext: _nextPage,
                      onSkip: _skipToPermissions,
                    );
                  }).toList()),

                  // Permissions page
                  _buildPermissionsPage(),
                ],
              ),
            ),

            // Page indicator
            Container(
              padding: EdgeInsets.symmetric(vertical: 2.h),
              child: PageIndicatorWidget(
                currentPage: _currentPage,
                totalPages: _onboardingData.length + 1,
                onPageTap: _goToPage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionsPage() {
    return Container(
      width: 100.w,
      height: 100.h,
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 4.h),
      child: Column(
        children: [
          SizedBox(height: 2.h),

          // Header
          Text(
            'Enable Essential Features',
            textAlign: TextAlign.center,
            style: AppTheme.lightTheme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),

          SizedBox(height: 1.h),

          Text(
            'Grant these permissions to unlock the full StashIt experience with intelligent content curation.',
            textAlign: TextAlign.center,
            style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),

          SizedBox(height: 4.h),

          // Permission cards
          Expanded(
            child: ListView.builder(
              itemCount: _permissionData.length,
              itemBuilder: (context, index) {
                final permission = _permissionData[index];
                bool isGranted = false;

                switch (permission["key"]) {
                  case 'notification':
                    isGranted = _notificationPermissionGranted;
                    break;
                  case 'location':
                    isGranted = _locationPermissionGranted;
                    break;
                  case 'share':
                    isGranted = _shareExtensionEnabled;
                    break;
                }

                return PermissionRequestWidget(
                  title: permission["title"] as String,
                  description: permission["description"] as String,
                  iconName: permission["iconName"] as String,
                  isGranted: isGranted,
                  onTap: () => _requestPermission(permission["key"] as String),
                );
              },
            ),
          ),

          SizedBox(height: 2.h),

          // Get Started button
          SizedBox(
            width: 85.w,
            height: 6.h,
            child: ElevatedButton(
              onPressed: _completeOnboarding,
              style: ElevatedButton.styleFrom(
                backgroundColor: _allPermissionsGranted
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.outline,
                foregroundColor: _allPermissionsGranted
                    ? AppTheme.lightTheme.colorScheme.onPrimary
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                elevation: _allPermissionsGranted ? 2 : 0,
                shadowColor: AppTheme.lightTheme.colorScheme.shadow,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Get Started',
                    style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                      color: _allPermissionsGranted
                          ? AppTheme.lightTheme.colorScheme.onPrimary
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  CustomIconWidget(
                    iconName: 'arrow_forward',
                    color: _allPermissionsGranted
                        ? AppTheme.lightTheme.colorScheme.onPrimary
                        : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 5.w,
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 1.h),

          // Skip option
          TextButton(
            onPressed: _completeOnboarding,
            child: Text(
              'Skip for now',
              style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.secondary,
              ),
            ),
          ),

          SizedBox(height: 2.h),
        ],
      ),
    );
  }
}
