// lib/presentation/reels_feed/widgets/reel_overlay.dart

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../models/media_content.dart';
import './video_embed_helper.dart';

/// Overlay displayed on top of each reel video.
/// Shows title, source platform badge, extracted MediaContent links (pills), and Notes button.
class ReelOverlay extends StatelessWidget {
  final MediaContent content;
  final List<MediaContent> siblingContent;
  final VoidCallback onNotesTap;
  final VoidCallback onContentTap;
  final Function(MediaContent) onSiblingTap;

  const ReelOverlay({
    super.key,
    required this.content,
    required this.siblingContent,
    required this.onNotesTap,
    required this.onContentTap,
    required this.onSiblingTap,
  });

  @override
  Widget build(BuildContext context) {
    final sourceUrl = content.sourceUrl ?? content.videoUrl ?? '';
    final platformName = VideoEmbedHelper.getPlatformName(sourceUrl);
    final hasNotes = content.personalMessage != null && content.personalMessage!.isNotEmpty;

    return Stack(
      children: [
        // Right side action buttons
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
            ],
          ),
        ),

        // Bottom section: title, source badge, content link
        Positioned(
          left: 0,
          right: 16.w,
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
                  SizedBox(height: 1.h),

                  // Content links — all MediaContent extracted from this video
                  _buildContentPills(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContentPills() {
    // Build a list of all content items: current + siblings
    final allContent = <MediaContent>[content, ...siblingContent];

    return SizedBox(
      height: 3.5.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: allContent.length,
        separatorBuilder: (_, __) => SizedBox(width: 2.w),
        itemBuilder: (context, index) {
          final item = allContent[index];
          return GestureDetector(
            onTap: () {
              if (index == 0) {
                onContentTap();
              } else {
                onSiblingTap(item);
              }
            },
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
                    _getContentTypeIcon(item.contentType),
                    color: Colors.white,
                    size: 13,
                  ),
                  SizedBox(width: 1.5.w),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 40.w),
                    child: Text(
                      item.title ?? 'Content',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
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
