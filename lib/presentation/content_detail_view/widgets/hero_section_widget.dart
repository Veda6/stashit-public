import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../core/app_export.dart';
import '../../../image_and_icon_data.dart';

class HeroSectionWidget extends StatefulWidget {
  final String imageUrl;
  final String? youtubeUrl;
  final String category;
  final String? sourceUrl;
  final String? processingLevel;

  const HeroSectionWidget({
    super.key,
    required this.imageUrl,
    this.youtubeUrl,
    required this.category,
    this.sourceUrl,
    this.processingLevel,
  });

  @override
  State<HeroSectionWidget> createState() => _HeroSectionWidgetState();
}

class _HeroSectionWidgetState extends State<HeroSectionWidget> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
  }

  List<Widget> _buildCarouselItems() {
    final hasValidImage = widget.imageUrl.isNotEmpty && widget.imageUrl.startsWith('http');
    final isNoneLevel = widget.processingLevel == 'NONE';

    final items = <Widget>[];

    if (hasValidImage) {
      items.add(
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.network(
            widget.imageUrl,
            width: double.infinity,
            height: 25.h,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _buildFallbackHero();
            },
          ),
        ),
      );
    } else if (isNoneLevel && widget.sourceUrl != null) {
      // For NONE-level bookmarks, show a styled domain card
      items.add(_buildBookmarkHero());
    } else {
      items.add(_buildFallbackHero());
    }
    if (widget.youtubeUrl != null && widget.youtubeUrl!.isNotEmpty) {
      final videoId = YoutubePlayer.convertUrlToId(widget.youtubeUrl!);
      if (videoId != null) {
        items.add(
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: YoutubePlayer(
              controller: YoutubePlayerController(
                initialVideoId: videoId,
                flags: const YoutubePlayerFlags(
                  autoPlay: false,
                  isLive: false,
                  disableDragSeek: true,
                  hideThumbnail: true,
                ),
              ),
              showVideoProgressIndicator: true,
              width: double.infinity,
              aspectRatio: 16 / 9,
            ),
          ),
        );
      } else {
        items.add(Center(child: Text('Invalid YouTube URL')));
      }
    }
    return items;
  }

  Widget _buildFallbackHero() {
    final assetPath = getCategoryAssetImage(widget.category);
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(
        assetPath,
        width: double.infinity,
        height: 25.h,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildBookmarkHero() {
    String domain = '';
    try {
      domain = Uri.parse(widget.sourceUrl!).host;
    } catch (_) {}

    final faviconUrl = domain.isNotEmpty
        ? 'https://www.google.com/s2/favicons?domain=$domain&sz=128'
        : '';

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        height: 25.h,
        color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.08),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (faviconUrl.isNotEmpty)
              Image.network(
                faviconUrl,
                width: 64,
                height: 64,
                errorBuilder: (_, __, ___) => Icon(
                  Icons.bookmark_rounded,
                  size: 64,
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
              )
            else
              Icon(
                Icons.bookmark_rounded,
                size: 64,
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
            SizedBox(height: 1.h),
            Text(
              domain.isNotEmpty ? domain : 'Bookmark',
              style: AppTheme.lightTheme.textTheme.bodyLarge?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final carouselItems = _buildCarouselItems();
    return Column(
      children: [
        SizedBox(
          height: 25.h,
          child: PageView.builder(
            controller: _pageController,
            itemCount: carouselItems.length,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) => carouselItems[index],
          ),
        ),
        if (carouselItems.length > 1)
          Padding(
            padding: EdgeInsets.only(top: 1.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                carouselItems.length,
                (index) => GestureDetector(
                  onTap: () {
                    _pageController.animateToPage(
                      index,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == index ? 16 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.primary.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ),
          )
      ],
    );
  }
}
