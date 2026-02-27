// lib/presentation/content_detail_view/widgets/content_info_widget.dart
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../core/app_export.dart';
import '../../../image_and_icon_data.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/snackbar_helper.dart';

class ContentInfoWidget extends StatefulWidget {
  final Map<String, dynamic> contentData;
  final List<Widget> extraDetails;

  const ContentInfoWidget({
    Key? key,
    required this.contentData,
    this.extraDetails = const [],
  }) : super(key: key);

  @override
  State<ContentInfoWidget> createState() => _ContentInfoWidgetState();
}

class _ContentInfoWidgetState extends State<ContentInfoWidget> {
  late final List<dynamic> mediaList;
  int _currentPage = 0;
  late final PageController _pageController;
  final Map<int, YoutubePlayerController> _youtubeControllers = {};

  @override
  void initState() {
    super.initState();
    mediaList = widget.contentData['mediaList'] as List<dynamic>? ?? [];
    _pageController = PageController(initialPage: _currentPage);
  }

  @override
  void dispose() {
    for (final controller in _youtubeControllers.values) {
      controller.dispose();
    }
    _pageController.dispose();
    super.dispose();
  }

  YoutubePlayerController _getYoutubeController(int index, String url) {
    if (_youtubeControllers.containsKey(index)) {
      return _youtubeControllers[index]!;
    }
    final videoId = YoutubePlayer.convertUrlToId(url) ?? '';
    final controller = YoutubePlayerController(
      initialVideoId: videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
        disableDragSeek: false,
        loop: false,
        isLive: false,
        forceHD: false,
        enableCaption: true,
        controlsVisibleAtStart: true,
        hideControls: false,
        hideThumbnail: false,
        showLiveFullscreenButton: false,
        useHybridComposition: true,
      ),
    );
    _youtubeControllers[index] = controller;
    return controller;
  }

  @override
  Widget build(BuildContext context) {
    final dynamic rawContentType = widget.contentData["contentType"];
    final String createdAtString = widget.contentData["createdAt"] as String? ?? '';
    final DateTime saveDate = DateTime.tryParse(createdAtString) ?? DateTime.now();
    final List<String>? highlights = (widget.contentData["highlights"] is List) ? List<String>.from(widget.contentData["highlights"]) : null;
    final String? sourceUrl = widget.contentData['sourceUrl'] as String?;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (mediaList.isNotEmpty) ...[
            SizedBox(
              height: 25.h,
              width: double.infinity,
              child: PageView.builder(
                controller: _pageController,
                itemCount: mediaList.length,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                itemBuilder: (context, index) {
                  final item = mediaList[index];
                  if (item['type'] == 'youtube') {
                    final url = item['url'] ?? '';
                    final videoId = YoutubePlayer.convertUrlToId(url);
                    if (videoId != null) {
                      return YoutubePlayer(
                        controller: _getYoutubeController(index, url),
                        showVideoProgressIndicator: true,
                        progressIndicatorColor: AppTheme.lightTheme.colorScheme.primary,
                        bottomActions: [
                          CurrentPosition(),
                          ProgressBar(isExpanded: true),
                          RemainingDuration(),
                        ],
                        onReady: () {},
                      );
                    } else {
                      return Center(child: Text('Invalid YouTube URL'));
                    }
                  } else if (item['type'] == 'image') {
                    final category = widget.contentData['categories']?.toString().split('.').last.toLowerCase() ?? 'miscellaneous';
                    final assetPath = getCategoryAssetImage(category);
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        item['url'],
                        width: double.infinity,
                        height: 25.h,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Center(
                          child: Image.asset(
                            assetPath,
                            width: double.infinity,
                            height: 25.h,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    );
                  } else {
                    return SizedBox.shrink();
                  }
                },
              ),
            ),
            SizedBox(height: 1.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                mediaList.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _currentPage == index ? Colors.black : Colors.grey[400],
                  ),
                ),
              ),
            ),
            SizedBox(height: 2.h),
          ],
          Row(
            children: [
              _buildCategoryBadge(rawContentType),
              if (sourceUrl != null && sourceUrl.isNotEmpty) ...[
                SizedBox(width: 2.w),
                GestureDetector(
                  onTap: () async {
                    if (!await launchUrl(Uri.parse(sourceUrl), mode: LaunchMode.externalApplication)) {
                      showErrorSnackBar(context, 'Failed', 'Could not launch URL');
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.link,
                          color: AppTheme.lightTheme.colorScheme.primary,
                          size: 16,
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          "Source",
                          style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Text(
                _formatDate(saveDate),
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          // User categories (if any)
          if (widget.contentData["userCategories"] != null &&
              (widget.contentData["userCategories"] as List).isNotEmpty) ...[
            Wrap(
              spacing: 2.w,
              runSpacing: 0.5.h,
              children: [
                ...(widget.contentData["userCategories"] as List).map((uc) =>
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFFDBA74)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.person_outline, size: 12, color: const Color(0xFF9A3412)),
                        SizedBox(width: 1.w),
                        Text(
                          uc.toString(),
                          style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                            color: const Color(0xFF9A3412),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.h),
          ],
          Text(
            widget.contentData["title"] as String,
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          if (widget.contentData["description"] != null) ...[
            SizedBox(height: 1.h),
            // --- ExpandableDescription replaces the plain Text widget for description ---
            ExpandableDescription(
              description: widget.contentData["description"] as String,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ],
          if (highlights != null && highlights.isNotEmpty) ...[
            SizedBox(height: 1.h),
            Text(
              "Highlights",
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 0.5.h),
            _buildHighlights(highlights),
          ],
          if (widget.extraDetails.isNotEmpty) ...widget.extraDetails,
        ],
      ),
    );
  }

  Widget _buildCategoryBadge(dynamic rawCategory) {
    final String label = _getContentTypeString(rawCategory);
    final _BadgeStyle badgeStyle = _getCategoryBadgeStyle(label);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: badgeStyle.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: badgeStyle.color,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            badgeStyle.icon,
            color: badgeStyle.color,
            size: 16,
          ),
          SizedBox(width: 1.w),
          Text(
            label,
            style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
              color: badgeStyle.color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _getContentTypeString(dynamic rawCategory) {
    if (rawCategory == null) return 'Miscellaneous';
    final categoryStr = rawCategory.toString().split('.').last;
    if (categoryStr.isEmpty) return 'Miscellaneous';
    final lower = categoryStr.toLowerCase();
    return lower[0].toUpperCase() + lower.substring(1);
  }

  _BadgeStyle _getCategoryBadgeStyle(String category) {
    switch (category.toLowerCase()) {
      case 'travel':
        return _BadgeStyle(
          color: AppTheme.lightTheme.colorScheme.primary,
          icon: Icons.flight,
        );
      case 'food':
        return _BadgeStyle(
          color: AppTheme.getWarningColor(true),
          icon: Icons.restaurant,
        );
      case 'events':
        return _BadgeStyle(
          color: AppTheme.getSuccessColor(true),
          icon: Icons.event,
        );
      case 'education':
        return _BadgeStyle(
          color: AppTheme.lightTheme.colorScheme.tertiary,
          icon: Icons.school,
        );
      default:
        return _BadgeStyle(
          color: AppTheme.lightTheme.colorScheme.secondary,
          icon: Icons.bookmark,
        );
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return "Today";
    } else if (difference.inDays == 1) {
      return "Yesterday";
    } else if (difference.inDays < 7) {
      return "${difference.inDays} days ago";
    } else {
      return "${date.day}/${date.month}/${date.year}";
    }
  }

  Widget _buildHighlights(List<String> highlights) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: highlights
          .map((highlight) => Padding(
                padding: const EdgeInsets.only(bottom: 4.0),
                child: Text(
                  highlight.replaceFirst(RegExp(r'^•\s*'), ''),
                  style: AppTheme.lightTheme.textTheme.bodyMedium,
                ),
              ))
          .toList(),
    );
  }
}

class _BadgeStyle {
  final Color color;
  final IconData icon;

  const _BadgeStyle({
    required this.color,
    required this.icon,
  });
}

///
/// ExpandableDescription widget: shows up to 3 lines with ellipsis,
/// and expands/collapses on "Read more"/"Show less" tap.
///
class ExpandableDescription extends StatefulWidget {
  final String description;
  final TextStyle? style;

  const ExpandableDescription({
    Key? key,
    required this.description,
    this.style,
  }) : super(key: key);

  @override
  State<ExpandableDescription> createState() => _ExpandableDescriptionState();
}

class _ExpandableDescriptionState extends State<ExpandableDescription> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final text = widget.description;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Use TextPainter to check if text exceeds 3 lines
        final span = TextSpan(text: text, style: widget.style ?? DefaultTextStyle.of(context).style);
        final tp = TextPainter(
          text: span,
          maxLines: 3,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: constraints.maxWidth);

        final isOverflow = tp.didExceedMaxLines;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              text,
              style: widget.style,
              maxLines: expanded ? null : 3,
              overflow: expanded ? TextOverflow.visible : TextOverflow.ellipsis,
            ),
            if (isOverflow)
              GestureDetector(
                onTap: () => setState(() => expanded = !expanded),
                child: Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    expanded ? 'Show less' : 'Read more',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
