import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/gemini/gemini_input_handler.dart';
import './widgets/content_card_widget.dart';
import './widgets/empty_state_widget.dart';
import './widgets/filter_chips_widget.dart';
import './widgets/notification_banner_widget.dart';
import './widgets/skeleton_card_widget.dart';
import '../../data/mock_data.dart';

// Import other pages
import '../content_categories/content_categories.dart';
import '../search_and_filter/search_and_filter.dart';
import '../profile_and_settings/profile_and_settings.dart';

class HomeFeed extends StatefulWidget {
  const HomeFeed({Key? key}) : super(key: key);

  @override
  State<HomeFeed> createState() => _HomeFeedState();
}

class _HomeFeedState extends State<HomeFeed> with TickerProviderStateMixin {
  void _testGeminiHandler() async {
    final handler = GeminiInputHandler();
    final testUrl = 'https://youtube.com/shorts/Hm9skCYxCMQ?si=phrjdmue84SbNXf1';

    final result = await handler.handleAndSendToGemini(testUrl, null);
    print(result);
  }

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

  // Mock Data
  final List<String> _categories = categories;
  final Map<String, int> _categoryCounts = categoryCounts;
  late List<Map<String, dynamic>> _contentList;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _scrollController.addListener(_onScroll);
    _contentList = getContentList();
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
    _tabController.index = 2;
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
    _tabController.index = 1;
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
        child: TabBarView(
          controller: _tabController,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            // Home tab
            Column(
              children: [
                _buildHeader(),
                _buildTestButton(),
                _buildFilterChips(),
                Expanded(child: _buildContent()),
              ],
            ),

            // Categories tab
            const ContentCategories(),

            // Search tab
            const SearchAndFilter(),

            // Profile tab
            const ProfileAndSettings(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  Widget _buildTestButton() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: ElevatedButton(
        onPressed: _testGeminiHandler,
        child: const Text('Test Gemini Handler'),
      ),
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
            'Stash-It',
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
                  return _isLoadingMore
                      ? const SkeletonCardWidget()
                      : null;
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
              childCount:
              filteredContent.length + (_isLoadingMore ? 1 : 0),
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
          _tabController.index = index; // no pushNamed here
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
        unselectedLabelColor:
        AppTheme.lightTheme.colorScheme.onSurfaceVariant,
        indicatorColor: AppTheme.lightTheme.colorScheme.primary,
        labelStyle: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle:
        AppTheme.lightTheme.textTheme.labelSmall,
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
