// lib/presentation/ai_planner/widgets/universal_block_card.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/app_export.dart';
import '../../../models/plan_block.dart';
import '../../../models/media_content.dart';
import '../../../image_and_icon_data.dart';

/// Universal card widget that displays plan blocks
/// Adapts display based on block type (instruction, activity, transition, note)
class UniversalBlockCard extends StatelessWidget {
  final PlanBlock block;
  final VoidCallback? onTap;
  final VoidCallback? onMediaContentTap;
  final bool showTravelInfo;

  const UniversalBlockCard({
    super.key,
    required this.block,
    this.onTap,
    this.onMediaContentTap,
    this.showTravelInfo = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Show travel transition if available
        if (showTravelInfo && block.getPlanProperty<String?>('travelTime', null) != null) _buildTravelIndicator(),
        // Main block card
        _buildBlockCard(context),
      ],
    );
  }

  Widget _buildTravelIndicator() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 0.5.h),
      child: Row(
        children: [
          Container(
            width: 2,
            height: 3.h,
            color: AppTheme.borderLight,
          ),
          SizedBox(width: 3.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.8.h),
            decoration: BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(block.icon ?? '🚗', style: const TextStyle(fontSize: 14)),
                SizedBox(width: 1.w),
                Text(
                  block.getPlanProperty<String>('travelTime', ''),
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondaryLight,
                  ),
                ),
                if (block.planProperties['distanceKm'] != null) ...[
                  Text(
                    ' • ${(block.planProperties['distanceKm'] as num).toStringAsFixed(1)} km',
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondaryLight,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlockCard(BuildContext context) {
    switch (block.blockType) {
      case PlanBlockType.instruction:
        return _buildInstructionCard();
      case PlanBlockType.activity:
        return _buildActivityCard(context);
      case PlanBlockType.transition:
        return _buildTransitionCard();
      case PlanBlockType.note:
        return _buildNoteCard();
    }
  }

  Widget _buildInstructionCard() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.5.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          if (block.icon != null) ...[
            Text(block.icon!, style: const TextStyle(fontSize: 18)),
            SizedBox(width: 2.w),
          ],
          if (block.timeSlot?.startTime != null) ...[
            Container(
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.4.h),
              decoration: BoxDecoration(
                color: AppTheme.primaryLight.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                block.timeSlot!.startTime!,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: AppTheme.primaryLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(width: 2.w),
          ],
          Expanded(
            child: Text(
              block.instruction ?? '',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard(BuildContext context) {
    final content = block.mediaContent;
    if (content == null) {
      return _buildInstructionCard(); // Fallback if no content
    }

    final category = content.categories?.firstOrNull?.toLowerCase() ?? 'travel';

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap ?? onMediaContentTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image header if available
            if (content.imageUrl != null) _buildImageHeader(content, category),
            // Content details
            Padding(
              padding: EdgeInsets.all(3.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Time and category row
                  Row(
                    children: [
                      if (block.timeSlot?.startTime != null) ...[
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.4.h),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryLight.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            block.timeSlot!.startTime!,
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: AppTheme.primaryLight,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(width: 2.w),
                      ],
                      if (content.categories != null && content.categories!.isNotEmpty) ...[
                        _buildCategoryChip(content.categories!.first, content.contentType),
                        const Spacer(),
                      ],
                      if (content.isFavorite)
                        Icon(
                          Icons.favorite,
                          size: 16,
                          color: AppTheme.errorLight,
                        ),
                    ],
                  ),
                  SizedBox(height: 1.h),
                  // Title
                  Text(
                    content.title ?? '',
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.sp,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  // Description
                  if (content.description != null) ...[
                    SizedBox(height: 0.5.h),
                    Text(
                      content.description!,
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondaryLight,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  // Location/City
                  if (content.city != null) ...[
                    SizedBox(height: 1.h),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppTheme.textSecondaryLight,
                        ),
                        SizedBox(width: 1.w),
                        Flexible(
                          child: Text(
                            content.city!,
                            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                              color: AppTheme.textSecondaryLight,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  // Plan-specific properties (e.g., reservation time)
                  if (block.planProperties.isNotEmpty) ...[
                    SizedBox(height: 1.h),
                    _buildPlanProperties(),
                  ],
                ],
              ),
            ),
            // Quick actions
            _buildQuickActions(content),
          ],
        ),
      ),
    );
  }

  Widget _buildImageHeader(MediaContent content, String category) {
    final assetPath = getCategoryAssetImage(category);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      child: CachedNetworkImage(
        imageUrl: content.imageUrl!,
        height: 14.h,
        width: double.infinity,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          height: 14.h,
          color: AppTheme.surfaceLight,
          child: const Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        errorWidget: (context, url, error) => Image.asset(
          assetPath,
          height: 14.h,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String category, ContentType? contentType) {
    final color = _getCategoryColor(contentType);
    final icon = _getCategoryIcon(contentType);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          SizedBox(width: 1.w),
          Text(
            category,
            style: TextStyle(
              fontSize: 10.sp,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanProperties() {
    final props = <Widget>[];

    if (block.planProperties.containsKey('reservationTime')) {
      props.add(_buildPropertyChip(Icons.event_available, block.planProperties['reservationTime'], AppTheme.successLight));
    }
    if (block.planProperties.containsKey('duration')) {
      props.add(_buildPropertyChip(Icons.timer_outlined, block.planProperties['duration'], AppTheme.primaryLight));
    }
    if (block.planProperties.containsKey('note')) {
      props.add(_buildPropertyChip(Icons.note_outlined, block.planProperties['note'], AppTheme.warningLight));
    }

    if (props.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 2.w,
      runSpacing: 0.5.h,
      children: props,
    );
  }

  Widget _buildPropertyChip(IconData icon, String value, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.4.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          SizedBox(width: 1.w),
          Text(
            value,
            style: TextStyle(
              fontSize: 10.sp,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(MediaContent content) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.2.h),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
        border: Border(top: BorderSide(color: AppTheme.borderLight, width: 0.5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          if (content.mapUrl != null || content.location != null) _buildActionButton(Icons.directions_outlined, 'Directions', () => _openDirections(content)),
          if (content.sourceUrl != null) _buildActionButton(Icons.open_in_new, 'Open', () => _openUrl(content.sourceUrl!)),
          _buildActionButton(Icons.info_outline, 'Details', onMediaContentTap ?? () {}),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppTheme.primaryLight),
            SizedBox(width: 1.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                color: AppTheme.primaryLight,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransitionCard() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.5.h),
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(block.icon ?? '🚗', style: const TextStyle(fontSize: 14)),
          SizedBox(width: 2.w),
          Text(
            block.getPlanProperty<String?>('travelTime', null) ?? block.instruction ?? 'Continue',
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.textSecondaryLight,
            ),
          ),
          if (block.planProperties['distanceKm'] != null) ...[
            Text(
              ' • ${(block.planProperties['distanceKm'] as num).toStringAsFixed(1)} km',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.textSecondaryLight,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNoteCard() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.5.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.warningLight.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.warningLight.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, size: 18, color: AppTheme.warningLight),
          SizedBox(width: 2.w),
          Expanded(
            child: Text(
              block.instruction ?? '',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.warningLight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openDirections(MediaContent content) {
    String url;
    if (content.mapUrl != null) {
      url = content.mapUrl!;
    } else if (content.location != null) {
      url = 'https://www.google.com/maps/dir/?api=1&destination=${content.location!.latitude},${content.location!.longitude}';
    } else {
      return;
    }
    launchUrl(Uri.parse(url));
  }

  void _openUrl(String url) {
    launchUrl(Uri.parse(url));
  }

  Color _getCategoryColor(ContentType? type) {
    switch (type) {
      case ContentType.FOOD:
        return AppTheme.warningLight;
      case ContentType.TRAVEL:
        return AppTheme.primaryLight;
      case ContentType.EVENTS:
        return const Color(0xFF9333EA);
      case ContentType.RECIPE:
        return const Color(0xFFEC4899);
      default:
        return AppTheme.secondaryLight;
    }
  }

  IconData _getCategoryIcon(ContentType? type) {
    switch (type) {
      case ContentType.FOOD:
        return Icons.restaurant;
      case ContentType.TRAVEL:
        return Icons.flight;
      case ContentType.EVENTS:
        return Icons.event;
      case ContentType.RECIPE:
        return Icons.restaurant_menu;
      default:
        return Icons.bookmark;
    }
  }
}
