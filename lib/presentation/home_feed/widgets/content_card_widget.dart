import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../models/media_content.dart';

class ContentCardWidget extends StatelessWidget {
  // final Map<String, dynamic> content;
  final MediaContent content;
  final VoidCallback? onTap;
  final VoidCallback? onShare;
  final VoidCallback? onArchive;
  final VoidCallback? onRecategorize;
  final VoidCallback? onDelete;

  const ContentCardWidget({
    Key? key,
    required this.content,
    this.onTap,
    this.onShare,
    this.onArchive,
    this.onRecategorize,
    this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final categoryList = content.categories;
    final category = (categoryList != null && categoryList.isNotEmpty) ? categoryList.first.toString() : 'Miscellaneous';

    final title = content.title ?? 'Untitled';
    final description = content.description ?? '';
    final imageUrl = content.imageUrl ?? '';
    final saveDate = content.createdAt ?? DateTime.now();
    final metadata = content.metadata is Map<String, dynamic> ? content.metadata as Map<String, dynamic> : <String, dynamic>{};

    return Slidable(
      key: ValueKey(content.id),
      startActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onShare?.call(),
            backgroundColor: AppTheme.lightTheme.colorScheme.primary,
            foregroundColor: Colors.white,
            icon: Icons.share,
            label: 'Share',
            borderRadius: BorderRadius.circular(12),
          ),
          SlidableAction(
            onPressed: (_) => onArchive?.call(),
            backgroundColor: AppTheme.getWarningColor(true),
            foregroundColor: Colors.white,
            icon: Icons.archive,
            label: 'Archive',
            borderRadius: BorderRadius.circular(12),
          ),
          SlidableAction(
            onPressed: (_) => onRecategorize?.call(),
            backgroundColor: AppTheme.getSuccessColor(true),
            foregroundColor: Colors.white,
            icon: Icons.category,
            label: 'Recategorize',
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onDelete?.call(),
            backgroundColor: AppTheme.lightTheme.colorScheme.error,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (imageUrl.isNotEmpty) _buildImageSection(imageUrl),
              Padding(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCategoryBadge(category),
                    SizedBox(height: 1.h),
                    _buildTitle(title),
                    if (description.isNotEmpty) ...[
                      SizedBox(height: 0.5.h),
                      _buildDescription(description),
                    ],
                    SizedBox(height: 1.h),
                    _buildMetadataSection(category, metadata),
                    SizedBox(height: 1.h),
                    _buildFooter(saveDate),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection(String imageUrl) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      child: CustomImageWidget(
        imageUrl: imageUrl,
        width: double.infinity,
        height: 20.h,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _buildCategoryBadge(String category) {
    Color badgeColor;
    IconData badgeIcon;

    switch (category.toLowerCase()) {
      case 'travel':
        badgeColor = AppTheme.lightTheme.colorScheme.primary;
        badgeIcon = Icons.flight;
        break;
      case 'food':
        badgeColor = AppTheme.getWarningColor(true);
        badgeIcon = Icons.restaurant;
        break;
      case 'events':
        badgeColor = AppTheme.getSuccessColor(true);
        badgeIcon = Icons.event;
        break;
      case 'education':
        badgeColor = AppTheme.lightTheme.colorScheme.tertiary;
        badgeIcon = Icons.school;
        break;
      default:
        badgeColor = AppTheme.lightTheme.colorScheme.secondary;
        badgeIcon = Icons.bookmark;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomIconWidget(
            iconName: _getIconName(badgeIcon),
            color: badgeColor,
            size: 14,
          ),
          SizedBox(width: 1.w),
          Text(
            category,
            style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
              color: badgeColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _getIconName(IconData icon) {
    if (icon == Icons.flight) return 'flight';
    if (icon == Icons.restaurant) return 'restaurant';
    if (icon == Icons.event) return 'event';
    if (icon == Icons.school) return 'school';
    return 'bookmark';
  }

  Widget _buildTitle(String title) {
    return Text(
      title,
      style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildDescription(String description) {
    return Text(
      description,
      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildMetadataSection(String category, Map<String, dynamic> metadata) {
    switch (category.toLowerCase()) {
      case 'travel':
        return _buildTravelMetadata(metadata);
      case 'food':
        return _buildFoodMetadata(metadata);
      case 'events':
        return _buildEventMetadata(metadata);
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTravelMetadata(Map<String, dynamic> metadata) {
    // Safely read all values as strings.
    final location = metadata['location']?.toString() ?? '';
    final weather = metadata['weather']?.toString() ?? '';
    final rating = metadata['rating']?.toString() ?? ''; // Read as String

    return Row(
      children: [
        if (location.isNotEmpty) ...[
          CustomIconWidget(
            iconName: 'location_on',
            color: AppTheme.lightTheme.colorScheme.primary,
            size: 16,
          ),
          SizedBox(width: 1.w),
          Expanded(
            child: Text(
              location, // Already a string
              style: AppTheme.lightTheme.textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
        if (weather.isNotEmpty) ...[
          SizedBox(width: 2.w),
          CustomIconWidget(
            iconName: 'wb_sunny',
            color: AppTheme.getWarningColor(true),
            size: 16,
          ),
          SizedBox(width: 1.w),
          Text(
            weather, // Already a string
            style: AppTheme.lightTheme.textTheme.bodySmall,
          ),
        ],
        if (rating.isNotEmpty && rating != "0.0" && rating != "0") ...[
          // Check string value
          SizedBox(width: 2.w),
          CustomIconWidget(
            iconName: 'star',
            color: AppTheme.getWarningColor(true),
            size: 16,
          ),
          SizedBox(width: 1.w),
          Text(
            rating, // Display the string directly
            style: AppTheme.lightTheme.textTheme.bodySmall,
          ),
        ],
      ],
    );
  }

  Widget _buildFoodMetadata(Map<String, dynamic> metadata) {
    // Safely read all values as strings.
    final restaurant = metadata['restaurant']?.toString() ?? '';
    final rating = metadata['rating']?.toString() ?? '';
    final priceRange = metadata['priceRange']?.toString() ?? '';

    return Row(
      children: [
        if (restaurant.isNotEmpty) ...[
          CustomIconWidget(
            iconName: 'store',
            color: AppTheme.getWarningColor(true),
            size: 16,
          ),
          SizedBox(width: 1.w),
          Expanded(
            child: Text(
              restaurant, // Already a string
              style: AppTheme.lightTheme.textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
        if (rating.isNotEmpty && rating != "0.0" && rating != "0") ...[
          SizedBox(width: 2.w),
          CustomIconWidget(
            iconName: 'star',
            color: AppTheme.getWarningColor(true),
            size: 16,
          ),
          SizedBox(width: 1.w),
          Text(
            rating, // Already a string
            style: AppTheme.lightTheme.textTheme.bodySmall,
          ),
        ],
        if (priceRange.isNotEmpty) ...[
          SizedBox(width: 2.w),
          Text(
            priceRange, // Already a string
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.getSuccessColor(true),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEventMetadata(Map<String, dynamic> metadata) {
    // Safely parse the date from a string
    final eventDateString = metadata['eventDate'] as String?;
    final eventDate = eventDateString != null ? DateTime.tryParse(eventDateString) : null;

    // Safely read venue as a string
    final venue = metadata['venue']?.toString() ?? '';

    return Row(
      children: [
        if (eventDate != null) ...[
          CustomIconWidget(
            iconName: 'schedule',
            color: AppTheme.getSuccessColor(true),
            size: 16,
          ),
          SizedBox(width: 1.w),
          Text(
            '${eventDate.day}/${eventDate.month}/${eventDate.year}',
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        if (venue.isNotEmpty) ...[
          SizedBox(width: 2.w),
          CustomIconWidget(
            iconName: 'place',
            color: AppTheme.lightTheme.colorScheme.primary,
            size: 16,
          ),
          SizedBox(width: 1.w),
          Expanded(
            child: Text(
              venue, // Already a string
              style: AppTheme.lightTheme.textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildFooter(DateTime saveDate) {
    final now = DateTime.now();
    final difference = now.difference(saveDate);
    String timeAgo;

    if (difference.inDays > 0) {
      timeAgo = '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      timeAgo = '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      timeAgo = '${difference.inMinutes}m ago';
    } else {
      timeAgo = 'Just now';
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Saved $timeAgo',
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          ),
        ),
        Row(
          children: [
            GestureDetector(
              onTap: onShare,
              child: Container(
                padding: EdgeInsets.all(1.w),
                child: CustomIconWidget(
                  iconName: 'share',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 18,
                ),
              ),
            ),
            SizedBox(width: 2.w),
            GestureDetector(
              onTap: onArchive,
              child: Container(
                padding: EdgeInsets.all(1.w),
                child: CustomIconWidget(
                  iconName: 'more_vert',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 18,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
