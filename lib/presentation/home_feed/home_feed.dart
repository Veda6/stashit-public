import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:sizer/sizer.dart';
import 'package:smartsave/models/media_content.dart';
import 'package:smartsave/services/api_service.dart';

import '../../core/app_export.dart';
import '../../data/mock_data.dart';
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

  final ApiService _apiService = ApiService();
  final List<MediaContent> _contentList = [];

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasNextPage = true;
  int _currentPage = 0;
  String _selectedCategory = 'All';
  String? _errorMessage;
  int _currentTabIndex = 0;

  bool _showNotificationBanner = true;
  final List<String> _categories = categories;
  final Map<String, int> _categoryCounts = categoryCounts;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _scrollController.addListener(_onScroll);

    _fetchContent(isRefresh: true);

    ReceiveSharingIntent.instance.getInitialMedia().then((List<SharedMediaFile> value) {
      if (value.isNotEmpty) {
        _handleSharedMedia(value);
      }
    });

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
    _intentDataStreamSubscription.cancel();
    super.dispose();
  }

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

  Future<void> _fetchContent({bool isRefresh = false}) async {
    if (_isLoading || _isLoadingMore) return;

    if (isRefresh) {
      setState(() {
        _isLoading = true;
        _currentPage = 0;
        _hasNextPage = true;
        _contentList.clear();
        _errorMessage = null;
      });
    } else {
      if (!_hasNextPage) return;
      setState(() {
        _isLoadingMore = true;
        _errorMessage = null;
      });
    }

    try {
      final int pageToFetch = isRefresh ? 0 : _currentPage + 1;

      final newItems = await _apiService.listMediaByCategory(
        _selectedCategory,
        page: pageToFetch,
        size: 10,
      );

      setState(() {
        if (isRefresh) {
          _contentList.clear();
        }
        _contentList.addAll(newItems);
        _currentPage = pageToFetch;

        if (newItems.length < 10) {
          _hasNextPage = false;
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load content: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fetchContent();
      });
    }
  }

  Future<void> _onRefresh() async {
    HapticFeedback.lightImpact();
    await _fetchContent(isRefresh: true);
  }

  void _onCategoryToggle(String category) {
    if (_selectedCategory == category) return;

    setState(() {
      _selectedCategory = category;
    });

    _fetchContent(isRefresh: true);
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

  void _deleteContent(MediaContent content) {
    HapticFeedback.lightImpact();
    _showDeleteConfirmation(content);
  }

  void _showDeleteConfirmation(MediaContent content) {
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
            'Are you sure you want to delete "${content.title ?? ''}"? This action cannot be undone.',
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
              onPressed: () async {
                Navigator.of(context).pop();
                setState(() {
                  _contentList.removeWhere((item) => item.id == content.id);
                });
                try {
                  await _apiService.deleteMediaContent(content.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Content deleted'), backgroundColor: Colors.green),
                  );
                } catch (e) {
                  setState(() {
                    _errorMessage = e.toString();
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to delete: $e'), backgroundColor: Colors.red),
                  );
                }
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
      selectedCategories: [_selectedCategory],
      onCategoryToggle: _onCategoryToggle,
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return ListView.builder(
        itemCount: 3,
        itemBuilder: (context, index) => const SkeletonCardWidget(),
      );
    }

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

    if (_contentList.isEmpty) {
      return EmptyStateWidget(
        onStartSaving: _showShareMenu,
        onViewTutorial: () {
          Navigator.pushNamed(context, AppRoutes.onboardingFlow);
        },
      );
    }

    return RefreshIndicator(
      onRefresh: _onRefresh,
      color: AppTheme.lightTheme.colorScheme.primary,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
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
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index == _contentList.length) {
                  return _hasNextPage ? const SkeletonCardWidget() : const SizedBox.shrink();
                }
                final contentModel = _contentList[index];
                return ContentCardWidget(
                  content: contentModel,
                  onTap: () => _navigateToContentDetail(contentModel),
                  onShare: () => _shareContent(contentModel.toJson()),
                  onArchive: () => _archiveContent(contentModel.toJson()),
                  onRecategorize: () => _recategorizeContent(contentModel.toJson()),
                  onDelete: () => _deleteContent(contentModel),
                );
              },
              childCount: _contentList.length + (_isLoadingMore && _hasNextPage ? 1 : 0),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: 10.h),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return SafeArea(
      child: Container(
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
            } else if (index == 1) {
              Navigator.pushReplacementNamed(context, AppRoutes.favorites); // <-- CHANGED: Route to favorites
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
                iconName: 'favorite',
                color: _currentTabIndex == 1 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Favorites',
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
