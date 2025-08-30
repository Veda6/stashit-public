import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/content_card_widget.dart';
import './widgets/empty_state_widget.dart';
import './widgets/filter_chips_widget.dart';
import './widgets/notification_banner_widget.dart';
import './widgets/skeleton_card_widget.dart';

class HomeFeed extends StatefulWidget {
  const HomeFeed({Key? key}) : super(key: key);

  @override
  State<HomeFeed> createState() => _HomeFeedState();
}

class _HomeFeedState extends State<HomeFeed> with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  final RefreshIndicator _refreshIndicatorKey = RefreshIndicator(
    onRefresh: () async {},
    child: const SizedBox.shrink(),
  );

  late TabController _tabController;

  // State variables
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _showNotificationBanner = true;
  List<String> _selectedCategories = ['All'];
  int _currentTabIndex = 0;

  // Mock data
  final List<String> _categories = [
    'All',
    'Travel',
    'Food',
    'Events',
    'Education',
    'Miscellaneous'
  ];
  final Map<String, int> _categoryCounts = {
    'All': 24,
    'Travel': 8,
    'Food': 6,
    'Events': 4,
    'Education': 3,
    'Miscellaneous': 3,
  };

  final List<Map<String, dynamic>> _contentList = [
    {
      "id": 1,
      "title": "Best Rooftop Restaurants in Tokyo",
      "description":
          "Discover amazing dining experiences with stunning city views. Perfect for romantic dinners and special occasions.",
      "category": "Food",
      "imageUrl":
          "https://images.pexels.com/photos/1581384/pexels-photo-1581384.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "saveDate": DateTime.now().subtract(const Duration(hours: 2)),
      "metadata": {
        "restaurant": "Sky Lounge Tokyo",
        "rating": 4.8,
        "priceRange": "\$\$\$",
        "cuisine": "Japanese Fusion"
      }
    },
    {
      "id": 2,
      "title": "Hidden Temples of Kyoto Walking Tour",
      "description":
          "Explore ancient temples away from tourist crowds. A spiritual journey through Japan's cultural heritage.",
      "category": "Travel",
      "imageUrl":
          "https://images.pexels.com/photos/161401/fushimi-inari-taisha-shrine-kyoto-japan-temple-161401.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "saveDate": DateTime.now().subtract(const Duration(hours: 5)),
      "metadata": {
        "location": "Kyoto, Japan",
        "weather": "22°C",
        "rating": 4.9,
        "duration": "4 hours"
      }
    },
    {
      "id": 3,
      "title": "Flutter Developer Conference 2024",
      "description":
          "Join the biggest Flutter community event of the year. Learn from Google engineers and community experts.",
      "category": "Events",
      "imageUrl":
          "https://images.pexels.com/photos/1181406/pexels-photo-1181406.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "saveDate": DateTime.now().subtract(const Duration(days: 1)),
      "metadata": {
        "eventDate": DateTime(2024, 10, 15),
        "venue": "Google Campus, Mountain View",
        "price": "\$299",
        "attendees": "2000+"
      }
    },
    {
      "id": 4,
      "title": "Machine Learning Fundamentals Course",
      "description":
          "Complete beginner-friendly course covering neural networks, deep learning, and practical applications.",
      "category": "Education",
      "imageUrl":
          "https://images.pexels.com/photos/8386440/pexels-photo-8386440.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "saveDate": DateTime.now().subtract(const Duration(days: 2)),
      "metadata": {
        "platform": "Coursera",
        "duration": "6 weeks",
        "level": "Beginner",
        "certificate": "Yes"
      }
    },
    {
      "id": 5,
      "title": "Authentic Ramen Recipe Collection",
      "description":
          "Master the art of making traditional Japanese ramen at home. Includes tonkotsu, miso, and shoyu varieties.",
      "category": "Food",
      "imageUrl":
          "https://images.pexels.com/photos/1907228/pexels-photo-1907228.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "saveDate": DateTime.now().subtract(const Duration(days: 3)),
      "metadata": {
        "restaurant": "Ramen Master Class",
        "rating": 4.7,
        "difficulty": "Intermediate",
        "cookTime": "3 hours"
      }
    },
    {
      "id": 6,
      "title": "Sustainable Travel Guide for Southeast Asia",
      "description":
          "Eco-friendly travel tips and destinations that support local communities while preserving natural beauty.",
      "category": "Travel",
      "imageUrl":
          "https://images.pexels.com/photos/1450353/pexels-photo-1450353.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "saveDate": DateTime.now().subtract(const Duration(days: 4)),
      "metadata": {
        "location": "Southeast Asia",
        "weather": "28°C",
        "rating": 4.6,
        "budget": "\$50/day"
      }
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _scrollController.addListener(_onScroll);
    _loadInitialContent();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreContent();
    }
  }

  Future<void> _loadInitialContent() async {
    setState(() => _isLoading = true);

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    setState(() => _isLoading = false);
  }

  Future<void> _loadMoreContent() async {
    if (_isLoadingMore) return;

    setState(() => _isLoadingMore = true);

    // Simulate loading more content
    await Future.delayed(const Duration(milliseconds: 1000));

    setState(() => _isLoadingMore = false);
  }

  Future<void> _onRefresh() async {
    HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 1200));
    setState(() {
      // Refresh content
    });
  }

  void _onCategoryToggle(String category) {
    setState(() {
      if (category == 'All') {
        _selectedCategories = ['All'];
      } else {
        _selectedCategories.remove('All');
        if (_selectedCategories.contains(category)) {
          _selectedCategories.remove(category);
        } else {
          _selectedCategories.add(category);
        }
        if (_selectedCategories.isEmpty) {
          _selectedCategories = ['All'];
        }
      }
    });
  }

  List<Map<String, dynamic>> _getFilteredContent() {
    if (_selectedCategories.contains('All')) {
      return _contentList;
    }
    return _contentList.where((content) {
      final category = content['category'] as String;
      return _selectedCategories.contains(category);
    }).toList();
  }

  void _showShareMenu() {
    Navigator.pushNamed(context, AppRoutes.shareExtensionInterface);
  }

  void _navigateToSearch() {
    Navigator.pushNamed(context, AppRoutes.searchAndFilter);
  }

  void _navigateToNotifications() {
    Navigator.pushNamed(context, AppRoutes.smartNotificationsSettings);
  }

  void _navigateToContentDetail(Map<String, dynamic> content) {
    Navigator.pushNamed(context, AppRoutes.contentDetailView);
  }

  void _shareContent(Map<String, dynamic> content) {
    HapticFeedback.lightImpact();
    // Implement share functionality
  }

  void _archiveContent(Map<String, dynamic> content) {
    HapticFeedback.lightImpact();
    // Implement archive functionality
  }

  void _recategorizeContent(Map<String, dynamic> content) {
    Navigator.pushNamed(context, AppRoutes.contentCategories);
  }

  void _deleteContent(Map<String, dynamic> content) {
    HapticFeedback.lightImpact();
    _showDeleteConfirmation(content);
  }

  void _showDeleteConfirmation(Map<String, dynamic> content) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Delete Content',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "${content['title']}"? This action cannot be undone.',
            style: AppTheme.lightTheme.textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Implement delete logic
              },
              child: Text(
                'Delete',
                style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildFilterChips(),
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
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
          // App Logo
          Container(
            padding: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: CustomIconWidget(
              iconName: 'bookmark',
              color: Colors.white,
              size: 24,
            ),
          ),
          SizedBox(width: 3.w),
          Text(
            'StashIt',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          const Spacer(),

          // Search shortcut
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

          // Notification bell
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
                    iconName: 'notifications',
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
      ),
    );
  }

  Widget _buildFilterChips() {
    return FilterChipsWidget(
      categories: _categories,
      categoryCounts: _categoryCounts,
      selectedCategories: _selectedCategories,
      onCategoryToggle: _onCategoryToggle,
    );
  }

  Widget _buildContent() {
    final filteredContent = _getFilteredContent();

    if (_isLoading) {
      return ListView.builder(
        itemCount: 3,
        itemBuilder: (context, index) => const SkeletonCardWidget(),
      );
    }

    if (filteredContent.isEmpty) {
      return EmptyStateWidget(
        onStartSaving: _showShareMenu,
        onViewTutorial: () {
          Navigator.pushNamed(context, AppRoutes.onboardingFlow);
        },
      );
    }

    return RefreshIndicator(
      key: _refreshIndicatorKey.key,
      onRefresh: _onRefresh,
      color: AppTheme.lightTheme.colorScheme.primary,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Notification banner
          if (_showNotificationBanner)
            SliverToBoxAdapter(
              child: NotificationBannerWidget(
                title: 'Location-Based Suggestion',
                message:
                    'You\'re near Tokyo Station! Check out that ramen place you saved last week.',
                actionText: 'View Now',
                onAction: () {
                  setState(() => _showNotificationBanner = false);
                },
                onDismiss: () {
                  setState(() => _showNotificationBanner = false);
                },
              ),
            ),

          // Content list
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index >= filteredContent.length) {
                  return _isLoadingMore ? const SkeletonCardWidget() : null;
                }

                final content = filteredContent[index];
                return ContentCardWidget(
                  content: content,
                  onTap: () => _navigateToContentDetail(content),
                  onShare: () => _shareContent(content),
                  onArchive: () => _archiveContent(content),
                  onRecategorize: () => _recategorizeContent(content),
                  onDelete: () => _deleteContent(content),
                );
              },
              childCount: filteredContent.length + (_isLoadingMore ? 1 : 0),
            ),
          ),

          // Bottom padding
          SliverToBoxAdapter(
            child: SizedBox(height: 10.h),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.scaffoldBackgroundColor,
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
          if (_currentTabIndex == index && index == 0) {
            _scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
            return;
          }
          setState(() => _currentTabIndex = index);
          if (index == 0) {
            Navigator.pushNamed(context, AppRoutes.homeFeed);
          } else if (index == 1) {
            Navigator.pushNamed(context, AppRoutes.contentCategories);
          } else if (index == 2) {
            Navigator.pushNamed(context, AppRoutes.searchAndFilter);
          } else if (index == 3) {
            Navigator.pushNamed(context, AppRoutes.profileAndSettings);
          }
        },
        tabs: [
          Tab(
            icon: CustomIconWidget(
              iconName: 'home',
              color: _currentTabIndex == 0
                  ? AppTheme.lightTheme.colorScheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            text: 'Home',
          ),
          Tab(
            icon: CustomIconWidget(
              iconName: 'category',
              color: _currentTabIndex == 1
                  ? AppTheme.lightTheme.colorScheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            text: 'Categories',
          ),
          Tab(
            icon: CustomIconWidget(
              iconName: 'search',
              color: _currentTabIndex == 2
                  ? AppTheme.lightTheme.colorScheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            text: 'Search',
          ),
          Tab(
            icon: CustomIconWidget(
              iconName: 'person',
              color: _currentTabIndex == 3
                  ? AppTheme.lightTheme.colorScheme.primary
                  : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            text: 'Profile',
          ),
        ],
        labelColor: AppTheme.lightTheme.colorScheme.primary,
        unselectedLabelColor: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
        indicatorColor: AppTheme.lightTheme.colorScheme.primary,
        labelStyle: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTheme.lightTheme.textTheme.labelSmall,
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: _showShareMenu,
      backgroundColor: AppTheme.lightTheme.colorScheme.primary,
      foregroundColor: Colors.white,
      elevation: 4,
      child: CustomIconWidget(
        iconName: 'add',
        color: Colors.white,
        size: 28,
      ),
    );
  }
}
