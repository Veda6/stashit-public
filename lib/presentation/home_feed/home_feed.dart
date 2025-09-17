import 'dart:async'; // Import async for StreamSubscription

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:sizer/sizer.dart';
import 'package:smartsave/models/media_content.dart';
import 'package:smartsave/services/api_service.dart';

import '../../core/app_export.dart';
import '../../data/mock_data.dart'; // We still use this for category chip names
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
  late TabController _tabController;
  late StreamSubscription _intentDataStreamSubscription;

  // --- API & State Management ---
  final ApiService _apiService = ApiService();
  final List<MediaContent> _contentList = []; // Holds our live data

  bool _isLoading = false; // For initial page load
  bool _isLoadingMore = false; // For pagination
  bool _hasNextPage = true; // To know when to stop fetching
  int _currentPage = 0;
  String _selectedCategory = 'All'; // Single-select for API
  String? _errorMessage; // To display API errors
  int _currentTabIndex = 0;

  // --- Mock Data (For UI Elements) ---
  bool _showNotificationBanner = true;
  final List<String> _categories = categories; // From mock_data.dart
  final Map<String, int> _categoryCounts = categoryCounts; // From mock_data.dart

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _scrollController.addListener(_onScroll);

    // --- Load initial content from API ---
    _fetchContent(isRefresh: true);

    // --- Sharing Intent Handler ---
    // Handle incoming media data when the app is first launched (from cold state)
    ReceiveSharingIntent.instance.getInitialMedia().then((List<SharedMediaFile> value) {
      if (value.isNotEmpty) {
        _handleSharedMedia(value);
      }
    });

    // Listen for incoming media data when the app is already running (hot state)
    _intentDataStreamSubscription = ReceiveSharingIntent.instance.getMediaStream().listen((List<SharedMediaFile> value) {
      if (value.isNotEmpty) {
        _handleSharedMedia(value);
      }
    }, onError: (err) {
      print("getSharedMediaStream error: $err");
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _tabController.dispose();
    _intentDataStreamSubscription.cancel(); // Don't forget to cancel the stream
    super.dispose();
  }

  // --- Sharing Logic (Unchanged) ---
  void _handleSharedMedia(List<SharedMediaFile> sharedFiles) {
    if (sharedFiles.isEmpty) return;

    final firstFile = sharedFiles.first;
    final Map<String, String> routeArguments = {};

    if (firstFile.type == SharedMediaType.text || firstFile.type == SharedMediaType.url) {
      if (firstFile.path.isNotEmpty) {
        routeArguments["url"] = firstFile.path;
      }
    } else if (firstFile.type == SharedMediaType.image || firstFile.type == SharedMediaType.video || firstFile.type == SharedMediaType.file) {
      if (firstFile.path.isNotEmpty) {
        routeArguments["filePath"] = firstFile.path;
      }
    } else {
      print("Received unknown share type: ${firstFile.type}. Ignoring.");
      return;
    }

    if (routeArguments.isNotEmpty) {
      Navigator.of(context).pushNamed(
        AppRoutes.shareExtensionInterface,
        arguments: routeArguments,
      );
    }
  }

  // --- Data Fetching Logic ---

  /// Core function to fetch content from the API, managing refresh and pagination.
  Future<void> _fetchContent({bool isRefresh = false}) async {
    // Prevent duplicate fetches if one is already in progress
    if (_isLoading || _isLoadingMore) return;

    // Set state for refresh (page 0) or pagination (page + 1)
    if (isRefresh) {
      setState(() {
        _isLoading = true;
        _currentPage = 0;
        _hasNextPage = true;
        _contentList.clear();
        _errorMessage = null;
      });
    } else {
      // This is a "load more" call
      if (!_hasNextPage) return; // No more pages to load
      setState(() {
        _isLoadingMore = true;
        _errorMessage = null;
      });
    }

    try {
      // Determine which page to fetch
      final int pageToFetch = isRefresh ? 0 : _currentPage + 1;

      // Fetch data from the API
      final newItems = await _apiService.listMediaByCategory(
        _selectedCategory,
        page: pageToFetch,
        size: 10,
      );

      setState(() {
        // If this was a refresh, replace the list. Otherwise, add to it.
        if (isRefresh) {
          _contentList.clear();
        }
        _contentList.addAll(newItems);
        _currentPage = pageToFetch;

        // If we received fewer than 10 items, we've reached the end
        if (newItems.length < 10) {
          _hasNextPage = false;
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
      // Optionally: show a SnackBar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load content: $e'), backgroundColor: Colors.red),
      );
    } finally {
      // Always stop loading indicators
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  void _onScroll() {
    // If user is near the bottom of the list, fetch more content
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      // Schedule the fetch to run *after* the current build/layout frame is complete.
      // This prevents the "setState() called during build" layout error.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fetchContent();
      });
    }
  }

  /// Triggered by pull-to-refresh
  Future<void> _onRefresh() async {
    HapticFeedback.lightImpact();
    await _fetchContent(isRefresh: true);
  }

  /// Handles category chip selection (now single-select)
  void _onCategoryToggle(String category) {
    // If the same category is tapped, do nothing
    if (_selectedCategory == category) return;

    setState(() {
      _selectedCategory = category;
    });

    // Fetch new content for this category from page 0
    _fetchContent(isRefresh: true);
  }

  // --- Navigation & Other Actions ---

  void _showShareMenu() {
    Navigator.pushNamed(context, AppRoutes.shareExtensionInterface);
  }

  void _navigateToSearch() {
    Navigator.pushNamed(context, AppRoutes.searchAndFilter);
  }

  void _navigateToNotifications() {
    Navigator.pushNamed(context, AppRoutes.smartNotificationsSettings);
  }

  void _navigateToContentDetail(MediaContent content) {
    Navigator.pushNamed(context, AppRoutes.contentDetailView, arguments: content);
  }

  void _shareContent(Map<String, dynamic> content) {
    HapticFeedback.lightImpact();
  }

  void _archiveContent(Map<String, dynamic> content) {
    HapticFeedback.lightImpact();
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
                // TODO: Implement actual API delete logic here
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

  // --- Build Methods ---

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
      selectedCategories: [_selectedCategory], // Pass the single string in a list
      onCategoryToggle: _onCategoryToggle,
    );
  }

  Widget _buildContent() {
    // Show skeleton loaders for the initial fetch
    if (_isLoading) {
      return ListView.builder(
        itemCount: 3,
        itemBuilder: (context, index) => const SkeletonCardWidget(),
      );
    }

    // Show error message if API call failed
    if (_errorMessage != null && _contentList.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(8.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomIconWidget(iconName: 'error_outline', size: 48, color: Colors.red),
              SizedBox(height: 2.h),
              Text('Failed to Load Content', style: AppTheme.lightTheme.textTheme.titleMedium),
              SizedBox(height: 1.h),
              Text(_errorMessage!, style: AppTheme.lightTheme.textTheme.bodySmall, textAlign: TextAlign.center),
              SizedBox(height: 2.h),
              ElevatedButton(
                onPressed: () => _fetchContent(isRefresh: true),
                child: Text('Retry'),
              )
            ],
          ),
        ),
      );
    }

    // Show Empty State widget if list is empty (after loading)
    if (_contentList.isEmpty) {
      return EmptyStateWidget(
        onStartSaving: _showShareMenu,
        onViewTutorial: () {
          Navigator.pushNamed(context, AppRoutes.onboardingFlow);
        },
      );
    }

    // Show the list of content
    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: AppTheme.lightTheme.colorScheme.primary,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          // Notification banner (can be removed if not needed)
          if (_showNotificationBanner)
            SliverToBoxAdapter(
              child: NotificationBannerWidget(
                title: 'Location-Based Suggestion',
                message: 'You\'re near Tokyo Station! Check out that ramen place you saved last week.',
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
                // Check if this index is the "load more" spinner
                if (index == _contentList.length) {
                  // We already checked _hasNextPage in _onScroll,
                  // but this ensures we don't build if we hit the end.
                  return _hasNextPage ? const SkeletonCardWidget() : const SizedBox.shrink();
                }

                // This is a regular content item
                final contentModel = _contentList[index];
                // Convert the API model to the Map the widget expects
                final contentMap = contentModel.toJson();

                return ContentCardWidget(
                  content: contentModel,
                  onTap: () => _navigateToContentDetail(contentModel),
                  onShare: () => _shareContent(contentMap),
                  onArchive: () => _archiveContent(contentMap),
                  onRecategorize: () => _recategorizeContent(contentMap),
                  onDelete: () => _deleteContent(contentMap),
                );
              },
              // Build list + 1 item for the loader if there is a next page
              childCount: _contentList.length + (_isLoadingMore && _hasNextPage ? 1 : 0),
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
            // Already on home, do nothing or refresh
          } else if (index == 1) {
            Navigator.pushReplacementNamed(context, AppRoutes.contentCategories);
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, AppRoutes.searchAndFilter);
          } else if (index == 3) {
            Navigator.pushReplacementNamed(context, AppRoutes.profileAndSettings);
          }
        },
        tabs: [
          Tab(
            icon: CustomIconWidget(
              iconName: 'home',
              color: _currentTabIndex == 0 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            text: 'Home',
          ),
          Tab(
            icon: CustomIconWidget(
              iconName: 'category',
              color: _currentTabIndex == 1 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            text: 'Categories',
          ),
          Tab(
            icon: CustomIconWidget(
              iconName: 'search',
              color: _currentTabIndex == 2 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 24,
            ),
            text: 'Search',
          ),
          Tab(
            icon: CustomIconWidget(
              iconName: 'person',
              color: _currentTabIndex == 3 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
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
