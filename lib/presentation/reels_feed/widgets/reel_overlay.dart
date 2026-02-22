// lib/presentation/reels_feed/widgets/reel_overlay.dart

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../models/media_content.dart';
import './video_embed_helper.dart';

/// Overlay displayed on top of each reel video.
/// Shows title, source platform badge, extracted MediaContent links, and action buttons.
class ReelOverlay extends StatelessWidget {
  final MediaContent content;
  final List<MediaContent> relatedContent;
  final bool isLoadingRelated;
  final VoidCallback onNotesTap;
  final VoidCallback onContentTap;
  final Function(MediaContent) onRelatedContentTap;

  const ReelOverlay({
    super.key,
    required this.content,
    required this.relatedContent,
    required this.isLoadingRelated,
    required this.onNotesTap,
    required this.onContentTap,
    required this.onRelatedContentTap,
  });

  @override
  Widget build(BuildContext context) {
    final sourceUrl = content.sourceUrl ?? content.videoUrl ?? '';
    final platformName = VideoEmbedHelper.getPlatformName(sourceUrl);
    final hasNotes = content.personalMessage != null && content.personalMessage!.isNotEmpty;

    return Stack(
      children: [
        // Right side action buttons (like YouTube Shorts)
        Positioned(
          right: 3.w,
          bottom: 12.h,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Notes button (like comments on Shorts)
              _ActionButton(
                icon: Icons.sticky_note_2_outlined,
                label: hasNotes ? 'Notes' : 'Note',
                onTap: onNotesTap,
                showDot: hasNotes,
              ),
              SizedBox(height: 2.5.h),
              // Content detail button
              _ActionButton(
                icon: Icons.info_outline_rounded,
                label: 'Details',
                onTap: onContentTap,
              ),
            ],
          ),
        ),

        // Bottom section: title, source badge, extracted content
        Positioned(
          left: 0,
          right: 16.w, // Leave room for action buttons
          bottom: 2.h,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Source platform badge
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 2.5.w, vertical: 0.5.h),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          VideoEmbedHelper.getPlatformIcon(sourceUrl),
                          style: const TextStyle(fontSize: 12),
                        ),
                        SizedBox(width: 1.w),
                        Text(
                          platformName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 1.h),

                  // Title
                  Text(
                    content.title ?? 'Untitled',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      shadows: [
                        Shadow(color: Colors.black54, blurRadius: 8),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 0.5.h),

                  // Description (truncated)
                  if (content.description != null && content.description!.isNotEmpty)
                    Text(
                      content.description!,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12,
                        shadows: const [
                          Shadow(color: Colors.black54, blurRadius: 6),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  SizedBox(height: 1.h),

                  // Extracted content links
                  if (isLoadingRelated)
                    Padding(
                      padding: EdgeInsets.only(top: 0.5.h),
                      child: SizedBox(
                        height: 14,
                        width: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.5,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                    )
                  else if (relatedContent.isNotEmpty)
                    SizedBox(
                      height: 4.h,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: relatedContent.length,
                        separatorBuilder: (_, __) => SizedBox(width: 2.w),
                        itemBuilder: (context, index) {
                          final related = relatedContent[index];
                          return GestureDetector(
                            onTap: () => onRelatedContentTap(related),
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.3),
                                  width: 0.5,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _getContentTypeIcon(related.contentType),
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                  SizedBox(width: 1.5.w),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(maxWidth: 40.w),
                                    child: Text(
                                      related.title ?? 'View',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  SizedBox(width: 1.w),
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    color: Colors.white.withValues(alpha: 0.7),
                                    size: 10,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  IconData _getContentTypeIcon(ContentType? type) {
    switch (type) {
      case ContentType.FOOD:
        return Icons.restaurant_rounded;
      case ContentType.TRAVEL:
        return Icons.place_rounded;
      case ContentType.RECIPE:
        return Icons.menu_book_rounded;
      case ContentType.EVENTS:
        return Icons.event_rounded;
      default:
        return Icons.link_rounded;
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool showDot;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.showDot = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 26),
              ),
              if (showDot)
                Positioned(
                  top: -2,
                  right: -2,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.blueAccent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w500,
              shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
            ),
          ),
        ],
      ),
    );
  }
}


