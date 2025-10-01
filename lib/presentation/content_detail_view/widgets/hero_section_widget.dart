import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../core/app_export.dart';
import '../../../image_and_icon_data.dart';

class HeroSectionWidget extends StatefulWidget {
  final String imageUrl;
  final String? youtubeUrl;
  final String category; // Added category

  const HeroSectionWidget({
    super.key,
    required this.imageUrl,
    this.youtubeUrl,
    required this.category, // Required category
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
    final items = <Widget>[
      ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.network(
          widget.imageUrl,
          width: double.infinity,
          height: 25.h,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            final assetPath = getCategoryAssetImage(widget.category);
            return Image.asset(
              assetPath,
              width: double.infinity,
              height: 25.h,
              fit: BoxFit.cover,
            );
          },
        ),
      ),
    ];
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
