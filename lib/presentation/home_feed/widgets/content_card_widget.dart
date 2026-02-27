import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../image_and_icon_data.dart';
import '../../../models/media_content.dart';
import '../../../services/api_service.dart';
import '../../../widgets/snackbar_helper.dart';

class ContentCardWidget extends StatefulWidget {
  final MediaContent content;
  final VoidCallback? onTap;
  final VoidCallback? onShare;
  final VoidCallback? onArchive;
  final VoidCallback? onRecategorize;
  final VoidCallback? onDelete;
  final ValueChanged<bool>? onFavoriteChanged;

  const ContentCardWidget({
    Key? key,
    required this.content,
    this.onTap,
    this.onShare,
    this.onArchive,
    this.onRecategorize,
    this.onDelete,
    this.onFavoriteChanged,
  }) : super(key: key);

  @override
  State<ContentCardWidget> createState() => _ContentCardWidgetState();
}

class _ContentCardWidgetState extends State<ContentCardWidget> {
  late bool _isFavorite;
  bool _isToggling = false; // To prevent multiple rapid taps
  final ApiService _apiService = ApiService(); // Add ApiService instance

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.content.isFavorite;
  }

  Future<void> _toggleFavorite() async {
    if (_isToggling) return;
    setState(() {
      _isToggling = true;
    });
    try {
      // Call the API to toggle favorite status
      final newStatus = await _apiService.toggleFavorite(widget.content.id);
      setState(() {
        _isFavorite = newStatus;
        widget.content.isFavorite = newStatus;
      });
      widget.onFavoriteChanged?.call(newStatus);
    } catch (e) {
      // Optionally show an error message
      showErrorSnackBar(context, 'Failed', 'Failed to update favorite status');
    } finally {
      setState(() {
        _isToggling = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = widget.content;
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
            onPressed: (_) => widget.onShare?.call(),
            backgroundColor: AppTheme.lightTheme.colorScheme.primary,
            foregroundColor: Colors.white,
            icon: Icons.share,
            label: 'Share',
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => widget.onDelete?.call(),
            backgroundColor: AppTheme.lightTheme.colorScheme.error,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: 'Delete',
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (content.hasValidImage)
                _buildImageSection(imageUrl)
              else if (content.isNoneLevel && content.sourceUrl != null)
                _buildBookmarkHeader(content.sourceUrl!)
              else if (imageUrl.isEmpty)
                const SizedBox.shrink()
              else
                _buildImageSection(imageUrl),
              Padding(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Dual category badges
                    Wrap(
                      spacing: 2.w,
                      runSpacing: 0.5.h,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _buildCategoryBadge(category),
                        if (content.userCategories != null && content.userCategories!.isNotEmpty) ...[
                          Container(width: 1, height: 14, color: AppTheme.borderLight),
                          ...content.userCategories!.map((uc) => _buildUserCategoryBadge(uc)),
                        ],
                      ],
                    ),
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

  // Widget _buildImageSection(String imageUrl) {
  //   return ClipRRect(
  //     borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
  //     child: CustomImageWidget(
  //       imageUrl: imageUrl,
  //       width: double.infinity,
  //       height: 20.h,
  //       fit: BoxFit.cover,
  //     ),
  //   );
  // }

  Widget _buildImageSection(String imageUrl) {
    final categoryList = widget.content.categories;
    final category = (categoryList != null && categoryList.isNotEmpty) ? categoryList.first.toString().toLowerCase() : 'miscellaneous';
    final assetPath = getCategoryAssetImage(category);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      child: Image.network(
        imageUrl,
        width: double.infinity,
        height: 20.h,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => Center(
          child: Image.asset(
            assetPath,
            width: double.infinity,
            height: 20.h,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  /// Compact header for NONE-level bookmarks that have no image.
  /// Shows a favicon from the domain + site name indicator.
  Widget _buildBookmarkHeader(String sourceUrl) {
    String domain = '';
    try {
      domain = Uri.parse(sourceUrl).host;
    } catch (_) {}

    final faviconUrl = domain.isNotEmpty
        ? 'https://www.google.com/s2/favicons?domain=$domain&sz=64'
        : '';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.06),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Row(
        children: [
          if (faviconUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.network(
                faviconUrl,
                width: 24,
                height: 24,
                errorBuilder: (_, __, ___) => Icon(Icons.bookmark_outline,
                    size: 24, color: AppTheme.lightTheme.colorScheme.primary),
              ),
            )
          else
            Icon(Icons.bookmark_outline,
                size: 24, color: AppTheme.lightTheme.colorScheme.primary),
          SizedBox(width: 2.w),
          Expanded(
            child: Text(
              domain.isNotEmpty ? domain : 'Bookmark',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.3.h),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'Bookmark',
              style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.primary,
                fontSize: 10,
              ),
            ),
          ),
        ],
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
        color: badgeColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: badgeColor.withOpacity(0.3)),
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

  Widget _buildUserCategoryBadge(String category) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.5.w, vertical: 0.4.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFDBA74)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person_outline, size: 11, color: const Color(0xFF9A3412)),
          SizedBox(width: 0.8.w),
          Text(
            category,
            style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
              color: const Color(0xFF9A3412),
              fontWeight: FontWeight.w600,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle(String title) {
    return Text(
      title,
      style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 17.sp,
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
        fontSize: 13.sp,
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
    final location = metadata['location']?.toString() ?? '';
    final weather = metadata['weather']?.toString() ?? '';
    final rating = metadata['rating']?.toString() ?? '';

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
              location,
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
            weather,
            style: AppTheme.lightTheme.textTheme.bodySmall,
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
            rating,
            style: AppTheme.lightTheme.textTheme.bodySmall,
          ),
        ],
      ],
    );
  }

  Widget _buildFoodMetadata(Map<String, dynamic> metadata) {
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
              restaurant,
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
            rating,
            style: AppTheme.lightTheme.textTheme.bodySmall,
          ),
        ],
        if (priceRange.isNotEmpty) ...[
          SizedBox(width: 2.w),
          Text(
            priceRange,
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
    final eventDateString = metadata['eventDate'] as String?;
    final eventDate = eventDateString != null ? DateTime.tryParse(eventDateString) : null;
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
              venue,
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
            // --- Heart button (favorite) with API integration ---
            GestureDetector(
              onTap: _toggleFavorite,
              child: Container(
                padding: EdgeInsets.all(1.w),
                child: _isToggling
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        _isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: _isFavorite ? AppTheme.errorLight : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        size: 20,
                      ),
              ),
            ),
            SizedBox(width: 2.w),
            GestureDetector(
              onTap: widget.onShare,
              child: Container(
                padding: EdgeInsets.all(1.w),
                child: CustomIconWidget(
                  iconName: 'share',
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 18,
                ),
              ),
            ),
            // SizedBox(width: 2.w),
            // GestureDetector(
            //   onTap: widget.onArchive,
            //   child: Container(
            //     padding: EdgeInsets.all(1.w),
            //     child: CustomIconWidget(
            //       iconName: 'more_vert',
            //       color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            //       size: 18,
            //     ),
            //   ),
            // ),
          ],
        ),
      ],
    );
  }
}
