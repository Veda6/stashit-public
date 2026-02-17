// lib/presentation/explore_map/widgets/map_content_preview_card.dart

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/app_export.dart';
import '../../../models/media_content.dart';
import '../../../services/map_service.dart';

class MapContentPreviewCard extends StatelessWidget {
  final MediaContent content;
  final VoidCallback onTap;
  final VoidCallback onClose;
  final LatLng? currentLocation;
  final MapService mapService;

  const MapContentPreviewCard({
    Key? key,
    required this.content,
    required this.onTap,
    required this.onClose,
    this.currentLocation,
    required this.mapService,
  }) : super(key: key);

  String _getDistanceText() {
    if (currentLocation == null || content.location == null) {
      return '';
    }

    final contentLatLng = LatLng(
      content.location!.latitude,
      content.location!.longitude,
    );

    final distance = mapService.calculateDistance(currentLocation!, contentLatLng);

    if (distance < 1) {
      return '${(distance * 1000).toStringAsFixed(0)} m away';
    }
    return '${distance.toStringAsFixed(1)} km away';
  }

  String _getTimeAgo() {
    if (content.createdAt == null) return '';

    final now = DateTime.now();
    final difference = now.difference(content.createdAt!);

    if (difference.inDays > 30) {
      final months = (difference.inDays / 30).floor();
      return 'Saved ${months}mo ago';
    } else if (difference.inDays > 0) {
      return 'Saved ${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return 'Saved ${difference.inHours}h ago';
    }
    return 'Saved recently';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 80,
                      height: 80,
                      child: content.imageUrl != null && content.imageUrl!.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: content.imageUrl!,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.grey[200],
                                child: const Center(
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: Colors.grey[200],
                                child: Icon(
                                  Icons.image_not_supported,
                                  color: Colors.grey[400],
                                ),
                              ),
                            )
                          : Container(
                              color: Colors.grey[200],
                              child: Icon(
                                Icons.image,
                                color: Colors.grey[400],
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Content details
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title
                        Text(
                          content.title ?? 'Untitled',
                          style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),

                        // Category & Distance
                        Row(
                          children: [
                            if (content.categories?.isNotEmpty == true) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  content.categories!.first,
                                  style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                                    color: AppTheme.lightTheme.colorScheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                            ],
                            if (currentLocation != null) ...[
                              Icon(
                                Icons.place,
                                size: 14,
                                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                _getDistanceText(),
                                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),

                        // Time ago & Favorite indicator
                        Row(
                          children: [
                            Text(
                              _getTimeAgo(),
                              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (content.isFavorite) ...[
                              const SizedBox(width: 8),
                              Icon(
                                Icons.favorite,
                                size: 14,
                                color: Colors.red,
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Close button and arrow
                  Column(
                    children: [
                      GestureDetector(
                        onTap: onClose,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          child: Icon(
                            Icons.close,
                            size: 20,
                            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Icon(
                        Icons.chevron_right,
                        size: 24,
                        color: AppTheme.lightTheme.colorScheme.primary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
