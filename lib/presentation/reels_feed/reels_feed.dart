// lib/presentation/reels_feed/reels_feed.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../models/media_content.dart';
import '../../services/api_service.dart';
import './widgets/reel_video_player.dart';
import './widgets/reel_overlay.dart';
import './widgets/reel_notes_sheet.dart';
import './widgets/video_embed_helper.dart';

class ReelsFeed extends StatefulWidget {
  const ReelsFeed({Key? key}) : super(key: key);

  @override
  State<ReelsFeed> createState() => _ReelsFeedState();
}

class _ReelsFeedState extends State<ReelsFeed> with TickerProviderStateMixin {
  late TabController _tabController;
  late PageController _pageController;
  late StreamSubscription _intentDataStreamSubscription;
  final ApiService _apiService = ApiService();

  final List<MediaContent> _reels = [];
  final Map<String, List<MediaContent>> _siblingsCache = {};
  final Map<String, bool> _loadingSiblings = {};

  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasNextPage = true;
  int _currentPage = 0;
  int _currentReelIndex = 0;
  int _currentTabIndex = 1; // Reels tab
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this, initialIndex: 1);
    _pageController = PageController();
    _fetchReels(isRefresh: true);

    ReceiveSharingIntent.instance.getInitialMedia().then((List<SharedMediaFile> value) {
      if (value.isNotEmpty) _handleSharedMedia(value);
    });
    _intentDataStreamSubscription = ReceiveSharingIntent.instance.getMediaStream().listen((List<SharedMediaFile> value) {
      if (value.isNotEmpty) _handleSharedMedia(value);
    }, onError: (err) {});
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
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

  Future<void> _fetchReels({bool isRefresh = false}) async {
    if (_isLoading && !isRefresh) return;
    if (_isLoadingMore) return;

    if (isRefresh) {
      setState(() {
        _isLoading = true;
        _currentPage = 0;
        _hasNextPage = true;
        _reels.clear();
        _errorMessage = null;
      });
    } else {
      if (!_hasNextPage) return;
      setState(() => _isLoadingMore = true);
    }

    try {
      final videoReels = await _apiService.getVideoReels(
        page: isRefresh ? 0 : _currentPage + 1,
        size: 20,
      );

      setState(() {
        if (isRefresh) {
          _reels.clear();
        }
        _reels.addAll(videoReels);
        _currentPage = isRefresh ? 0 : _currentPage + 1;
        _hasNextPage = videoReels.length >= 20;
        _isLoading = false;
        _isLoadingMore = false;
      });

      // Pre-fetch siblings for first reels
      if (isRefresh && _reels.isNotEmpty) {
        _fetchSiblingsFor(0);
        if (_reels.length > 1) _fetchSiblingsFor(1);
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  String _getVideoUrl(MediaContent content) {
    final sourceUrl = content.sourceUrl ?? '';
    if (sourceUrl.isNotEmpty && VideoEmbedHelper.detectPlatform(sourceUrl) != VideoPlatform.unknown) {
      return sourceUrl;
    }
    if (content.videoUrl != null && content.videoUrl!.isNotEmpty) {
      return content.videoUrl!;
    }
    return sourceUrl;
  }

  void _onPageChanged(int index) {
    setState(() => _currentReelIndex = index);

    // Load more when nearing the end
    if (index >= _reels.length - 3 && _hasNextPage && !_isLoadingMore) {
      _fetchReels();
    }

    // Fetch siblings for current and next reel
    _fetchSiblingsFor(index);
    if (index + 1 < _reels.length) _fetchSiblingsFor(index + 1);
  }

  void _fetchSiblingsFor(int index) {
    if (index < 0 || index >= _reels.length) return;
    final content = _reels[index];
    if (_siblingsCache.containsKey(content.id) || _loadingSiblings[content.id] == true) return;
    _loadingSiblings[content.id] = true;
    _apiService.getSiblingContent(content.id).then((siblings) {
      if (mounted) {
        setState(() {
          _siblingsCache[content.id] = siblings;
          _loadingSiblings[content.id] = false;
        });
      }
    }).catchError((_) {
      if (mounted) setState(() => _loadingSiblings[content.id] = false);
    });
  }

  void _openNotesSheet(MediaContent content) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ReelNotesSheet(
        content: content,
        onNotesSaved: (newNotes) {
          final index = _reels.indexWhere((r) => r.id == content.id);
          if (index != -1) {
            setState(() {
              _reels[index] = MediaContent(
                id: content.id,
                sourceUrl: content.sourceUrl,
                personalMessage: newNotes.isEmpty ? null : newNotes,
                schemaVersion: content.schemaVersion,
                title: content.title,
                description: content.description,
                imageUrl: content.imageUrl,
                videoUrl: content.videoUrl,
                city: content.city,
                categories: content.categories,
                tags: content.tags,
                mapUrl: content.mapUrl,
                contentType: content.contentType,
                metadata: content.metadata,
                createdBy: content.createdBy,
                createdAt: content.createdAt,
                metaDataText: content.metaDataText,
                location: content.location,
                isFavorite: content.isFavorite,
              );
            });
          }
        },
      ),
    );
  }

  void _navigateToContentDetail(MediaContent content) {
    Navigator.pushNamed(
      context,
      AppRoutes.contentDetailView,
      arguments: content,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Reels',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (_errorMessage != null && _reels.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: Colors.white54, size: 48),
              SizedBox(height: 2.h),
              Text(
                'Failed to load reels',
                style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 1.h),
              Text(
                _errorMessage!,
                style: TextStyle(color: Colors.white38, fontSize: 12),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 2.h),
              ElevatedButton(
                onPressed: () => _fetchReels(isRefresh: true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white24,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_reels.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.video_library_outlined, color: Colors.white38, size: 64),
              SizedBox(height: 2.h),
              Text(
                'No video reels yet',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 1.h),
              Text(
                'Save video links from YouTube, Instagram, TikTok and more to see them here as reels!',
                style: TextStyle(color: Colors.white54, fontSize: 13),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return PageView.builder(
      controller: _pageController,
      scrollDirection: Axis.vertical,
      itemCount: _reels.length,
      onPageChanged: _onPageChanged,
      itemBuilder: (context, index) {
        final content = _reels[index];
        final videoUrl = _getVideoUrl(content);
        final siblings = _siblingsCache[content.id] ?? [];

        return Stack(
          fit: StackFit.expand,
          children: [
            // Video player
            ReelVideoPlayer(
              videoUrl: videoUrl,
              isActive: index == _currentReelIndex,
              thumbnailUrl: content.imageUrl,
              contentId: content.id,
            ),

            // Gradient overlay for readability at bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 30.h,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.7),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Content overlay
            ReelOverlay(
              content: content,
              siblingContent: siblings,
              onNotesTap: () => _openNotesSheet(content),
              onContentTap: () => _navigateToContentDetail(content),
              onSiblingTap: (sibling) => _navigateToContentDetail(sibling),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBottomNavigation() {
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.black,
          border: Border(
            top: BorderSide(
              color: Colors.white.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
        ),
        child: TabBar(
          controller: _tabController,
          onTap: (index) {
            setState(() => _currentTabIndex = index);
            if (index == 0) {
              Navigator.pushReplacementNamed(context, AppRoutes.homeFeed);
            } else if (index == 1) {
              // Already on Reels
            } else if (index == 2) {
              Navigator.pushReplacementNamed(context, AppRoutes.favorites);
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
                color: _currentTabIndex == 0 ? Colors.white : Colors.white54,
                size: 24,
              ),
              child: Text('Home', style: TextStyle(color: _currentTabIndex == 0 ? Colors.white : Colors.white54, fontSize: 10)),
            ),
            Tab(
              icon: Icon(
                Icons.play_circle_outline_rounded,
                color: _currentTabIndex == 1 ? Colors.white : Colors.white54,
                size: 24,
              ),
              child: Text('Reels', style: TextStyle(color: _currentTabIndex == 1 ? Colors.white : Colors.white54, fontSize: 10)),
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'favorite',
                color: _currentTabIndex == 2 ? Colors.white : Colors.white54,
                size: 24,
              ),
              child: Text('Favs', style: TextStyle(color: _currentTabIndex == 2 ? Colors.white : Colors.white54, fontSize: 10)),
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'map',
                color: _currentTabIndex == 3 ? Colors.white : Colors.white54,
                size: 24,
              ),
              child: Text('Explore', style: TextStyle(color: _currentTabIndex == 3 ? Colors.white : Colors.white54, fontSize: 10)),
            ),
            Tab(
              icon: Icon(
                Icons.auto_awesome,
                color: _currentTabIndex == 4 ? Colors.white : Colors.white54,
                size: 24,
              ),
              child: Text('AI Plan', style: TextStyle(color: _currentTabIndex == 4 ? Colors.white : Colors.white54, fontSize: 10)),
            ),
          ],
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          indicatorColor: Colors.white,
          labelStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
        ),
      ),
    );
  }
}

