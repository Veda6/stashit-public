// lib/presentation/reels_feed/reels_feed.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../models/media_content.dart';
import '../../services/api_service.dart';
import './widgets/reel_video_player.dart';
import './widgets/reel_overlay.dart';
import './widgets/reel_notes_page.dart';
import './widgets/video_embed_helper.dart';

class ReelsFeed extends StatefulWidget {
  const ReelsFeed({Key? key}) : super(key: key);

  @override
  State<ReelsFeed> createState() => _ReelsFeedState();
}

class _ReelsFeedState extends State<ReelsFeed> with TickerProviderStateMixin {
  late TabController _tabController;
  late PageController _pageController;
  final ApiService _apiService = ApiService();

  final List<MediaContent> _reels = [];
  final Map<String, List<MediaContent>> _relatedContentCache = {};
  final Map<String, bool> _loadingRelated = {};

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
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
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
        _relatedContentCache.clear();
        _errorMessage = null;
      });
    } else {
      if (!_hasNextPage) return;
      setState(() => _isLoadingMore = true);
    }

    try {
      // Fetch all content and filter for video items on the client side
      final allContent = await _apiService.listMediaByCategory(
        'All',
        page: isRefresh ? 0 : _currentPage + 1,
        size: 20,
      );

      final videoContent = allContent
          .where((mc) =>
              (mc.videoUrl != null && mc.videoUrl!.isNotEmpty) ||
              _isVideoSourceUrl(mc.sourceUrl))
          .toList();

      // Deduplicate by source video — for YouTube normalize to video ID,
      // since the same video can appear as youtube.com/watch?v=X, /shorts/X, youtu.be/X
      final seen = <String>{};
      if (!isRefresh) {
        for (final mc in _reels) {
          final key = _deduplicationKey(mc);
          if (key.isNotEmpty) seen.add(key);
        }
      }
      final deduped = <MediaContent>[];
      for (final mc in videoContent) {
        final key = _deduplicationKey(mc);
        if (key.isNotEmpty && seen.add(key)) {
          deduped.add(mc);
        }
      }

      setState(() {
        if (isRefresh) {
          _reels.clear();
        }
        _reels.addAll(deduped);
        _currentPage = isRefresh ? 0 : _currentPage + 1;
        _hasNextPage = allContent.length >= 20;
        _isLoading = false;
        _isLoadingMore = false;
      });

      // Pre-fetch related content for first few reels
      for (int i = 0; i < _reels.length && i < 3; i++) {
        _fetchRelatedContent(_reels[i]);
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
        _isLoadingMore = false;
      });
    }
  }

  bool _isVideoSourceUrl(String? url) {
    if (url == null || url.isEmpty) return false;
    final lower = url.toLowerCase();
    return lower.contains('youtube.com') ||
        lower.contains('youtu.be') ||
        lower.contains('instagram.com/reel') ||
        lower.contains('instagram.com/p/') ||
        lower.contains('tiktok.com') ||
        lower.contains('facebook.com/watch') ||
        lower.contains('fb.watch') ||
        lower.contains('twitter.com') && lower.contains('/video') ||
        lower.contains('x.com') && lower.contains('/status');
  }

  Future<void> _fetchRelatedContent(MediaContent content) async {
    if (_relatedContentCache.containsKey(content.id)) return;
    if (_loadingRelated[content.id] == true) return;

    _loadingRelated[content.id] = true;
    if (mounted) setState(() {});

    try {
      final related = await _apiService.getRelatedContent(content.id, limit: 5);
      _relatedContentCache[content.id] = related;
    } catch (_) {
      _relatedContentCache[content.id] = [];
    } finally {
      _loadingRelated[content.id] = false;
      if (mounted) setState(() {});
    }
  }

  String _getVideoUrl(MediaContent content) {
    // For YouTube: prefer sourceUrl (the page URL) since videoUrl might be
    // a direct stream URL that doesn't work with embed
    final sourceUrl = content.sourceUrl ?? '';
    if (_isVideoSourceUrl(sourceUrl)) {
      return sourceUrl;
    }
    // Fallback to videoUrl
    if (content.videoUrl != null && content.videoUrl!.isNotEmpty) {
      return content.videoUrl!;
    }
    return sourceUrl;
  }

  /// Normalize video URL to a dedup key.
  /// For YouTube, extract video ID so youtube.com/watch?v=X, /shorts/X, youtu.be/X all map to same key.
  String _deduplicationKey(MediaContent content) {
    final url = _getVideoUrl(content);
    final platform = VideoEmbedHelper.detectPlatform(url);
    if (platform == VideoPlatform.youtube) {
      final videoId = VideoEmbedHelper.extractYoutubeVideoId(url);
      return videoId != null ? 'yt:$videoId' : url.toLowerCase().trim();
    }
    return url.toLowerCase().trim();
  }

  void _onPageChanged(int index) {
    setState(() => _currentReelIndex = index);

    // Pre-fetch related content for nearby reels
    for (int i = index; i < _reels.length && i < index + 3; i++) {
      _fetchRelatedContent(_reels[i]);
    }

    // Load more when nearing the end
    if (index >= _reels.length - 3 && _hasNextPage && !_isLoadingMore) {
      _fetchReels();
    }
  }

  void _openNotesPage(MediaContent content) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReelNotesPage(
          content: content,
          onNotesSaved: (newNotes) {
            // Update the local content's personalMessage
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
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              SizedBox(height: 1.h),
              TextButton(
                onPressed: () => _fetchReels(isRefresh: true),
                child: Text('Retry'),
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
        final related = _relatedContentCache[content.id] ?? [];
        final isLoadingRelated = _loadingRelated[content.id] == true;

        return Stack(
          fit: StackFit.expand,
          children: [
            // Video player
            ReelVideoPlayer(
              videoUrl: videoUrl,
              isActive: index == _currentReelIndex,
            ),

            // Gradient overlay for readability at bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              height: 40.h,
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
              relatedContent: related,
              isLoadingRelated: isLoadingRelated,
              onNotesTap: () => _openNotesPage(content),
              onContentTap: () => _navigateToContentDetail(content),
              onRelatedContentTap: (related) => _navigateToContentDetail(related),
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
              child: Text('Favorites', style: TextStyle(color: _currentTabIndex == 2 ? Colors.white : Colors.white54, fontSize: 10)),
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








