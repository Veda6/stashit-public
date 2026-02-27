// lib/presentation/favorites_feed/favorites_feed.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:sizer/sizer.dart';
import 'package:saveitai/models/media_content.dart';
import 'package:saveitai/services/api_service.dart';
import '../../widgets/snackbar_helper.dart';
import '../../widgets/common_header_widget.dart';

import '../../core/app_export.dart';
import '../../data/mock_data.dart';
import '../home_feed/widgets/content_card_widget.dart';
import '../home_feed/widgets/empty_state_widget.dart';
import '../home_feed/widgets/filter_chips_widget.dart';
import '../home_feed/widgets/skeleton_card_widget.dart';

class FavoritesFeed extends StatefulWidget {
  const FavoritesFeed({Key? key}) : super(key: key);

  @override
  State<FavoritesFeed> createState() => _FavoritesFeedState();
}

class _FavoritesFeedState extends State<FavoritesFeed> with TickerProviderStateMixin {
  final ScrollController _scrollController = ScrollController();
  late TabController _tabController;
  late StreamSubscription _intentDataStreamSubscription;

  final ApiService _apiService = ApiService();
  final List<MediaContent> _favoritesList = [];

  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasNextPage = true;
  int _currentPage = 0;
  String _selectedCategory = 'All';
  String? _errorMessage;
  int _currentTabIndex = 2; // <-- Set to Favorites tab

  final List<String> _categories = categories;
  final Map<String, int> _categoryCounts = categoryCounts;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this, initialIndex: 2);
    _scrollController.addListener(_onScroll);
    _fetchFavorites(isRefresh: true);

    ReceiveSharingIntent.instance.getInitialMedia().then((List<SharedMediaFile> value) {
      if (value.isNotEmpty) _handleSharedMedia(value);
    });
    _intentDataStreamSubscription = ReceiveSharingIntent.instance.getMediaStream().listen((List<SharedMediaFile> value) {
      if (value.isNotEmpty) _handleSharedMedia(value);
    }, onError: (err) {});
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
      if (firstFile.path.isNotEmpty) routeArguments["url"] = firstFile.path;
    } else if (firstFile.type == SharedMediaType.image || firstFile.type == SharedMediaType.video || firstFile.type == SharedMediaType.file) {
      if (firstFile.path.isNotEmpty) routeArguments["filePath"] = firstFile.path;
    }
    if (routeArguments.isNotEmpty) {
      ReceiveSharingIntent.instance.reset();
      Navigator.of(context).pushNamed(AppRoutes.shareExtensionInterface, arguments: routeArguments);
    }
  }

  Future<void> _fetchFavorites({bool isRefresh = false}) async {
    if (_isLoading || _isLoadingMore) return;

    if (isRefresh) {
      setState(() {
        _isLoading = true;
        _currentPage = 0;
        _hasNextPage = true;
        _favoritesList.clear();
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

      // Changed to getFavorites
      final newItems = await _apiService.getFavorites(
        _selectedCategory,
        page: pageToFetch,
        size: 10,
      );

      setState(() {
        if (isRefresh) {
          _favoritesList.clear();
        }
        _favoritesList.addAll(newItems);
        _currentPage = pageToFetch;

        if (newItems.length < 10) {
          _hasNextPage = false;
        }
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
      showErrorSnackBar(context, 'Failed', 'Failed to load favorites: $e');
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
        _fetchFavorites();
      });
    }
  }

  Future<void> _onRefresh() async {
    HapticFeedback.lightImpact();
    await _fetchFavorites(isRefresh: true);
  }

  void _onCategoryToggle(String category) {
    if (_selectedCategory == category) return;

    setState(() {
      _selectedCategory = category;
    });

    _fetchFavorites(isRefresh: true);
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
                  _favoritesList.removeWhere((item) => item.id == content.id);
                });
                try {
                  await _apiService.deleteMediaContent(content.id);
                  showSuccessSnackBar(context, 'Deleted', 'Content deleted');
                } catch (e) {
                  setState(() {
                    _errorMessage = e.toString();
                  });
                  showErrorSnackBar(context, 'Failed', 'Failed to delete: $e');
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
            const CommonHeaderWidget(
              title: 'Favorites',
            ),
            _buildFilterChips(),
            Expanded(
              child: _buildContent(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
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

    if (_errorMessage != null && _favoritesList.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(8.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomIconWidget(iconName: 'error_outline', size: 48, color: Colors.red),
              SizedBox(height: 2.h),
              Text('Failed to Load Favorites', style: AppTheme.lightTheme.textTheme.titleMedium),
              SizedBox(height: 1.h),
              Text(_errorMessage!, style: AppTheme.lightTheme.textTheme.bodySmall, textAlign: TextAlign.center),
              SizedBox(height: 2.h),
              ElevatedButton(
                onPressed: () => _fetchFavorites(isRefresh: true),
                child: Text('Retry'),
              )
            ],
          ),
        ),
      );
    }

    if (_favoritesList.isEmpty) {
      return EmptyStateWidget(
        onStartSaving: () {},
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
          // NotificationBannerWidget intentionally omitted
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index == _favoritesList.length) {
                  return _hasNextPage ? const SkeletonCardWidget() : const SizedBox.shrink();
                }
                final contentModel = _favoritesList[index];
                return ContentCardWidget(
                  content: contentModel,
                  onTap: () => _navigateToContentDetail(contentModel),
                  onShare: () => _shareContent(contentModel.toJson()),
                  onArchive: () => _archiveContent(contentModel.toJson()),
                  onRecategorize: () => _recategorizeContent(contentModel.toJson()),
                  onDelete: () => _deleteContent(contentModel),
                );
              },
              childCount: _favoritesList.length + (_isLoadingMore && _hasNextPage ? 1 : 0),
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
            if (_currentTabIndex == index && index == 2) {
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
              Navigator.pushReplacementNamed(context, AppRoutes.reels);
            } else if (index == 2) {
              // Already on favorites
            } else if (index == 3) {
              Navigator.pushReplacementNamed(context, AppRoutes.exploreMap);
            } else if (index == 4) {
              Navigator.pushReplacementNamed(context, AppRoutes.aiPlanner);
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
              icon: Icon(
                Icons.play_circle_outline_rounded,
                color: _currentTabIndex == 1 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Reels',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'favorite',
                color: _currentTabIndex == 2
                    ? AppTheme.errorLight // Red when selected
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Favs',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'map',
                color: _currentTabIndex == 3 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'Explore',
            ),
            Tab(
              icon: Icon(
                Icons.auto_awesome,
                color: _currentTabIndex == 4 ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
              text: 'AI Plan',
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
}
