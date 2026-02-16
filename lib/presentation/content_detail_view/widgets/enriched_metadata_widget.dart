import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/app_export.dart';
import '../../../image_and_icon_data.dart';
import '../../../key_formatter.dart';

/// A widget that displays expandable text with "Show more" / "Show less" functionality
class ExpandableText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final int maxLines;
  final bool isLink;
  final VoidCallback? onLinkTap;

  const ExpandableText({
    super.key,
    required this.text,
    this.style,
    this.maxLines = 2,
    this.isLink = false,
    this.onLinkTap,
  });

  @override
  State<ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<ExpandableText> {
  bool _isExpanded = false;
  bool _hasOverflow = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Create a text painter to check if text overflows
        final textSpan = TextSpan(
          text: widget.text,
          style: widget.style ?? AppTheme.lightTheme.textTheme.bodyMedium,
        );
        final textPainter = TextPainter(
          text: textSpan,
          maxLines: widget.maxLines,
          textDirection: TextDirection.ltr,
        );
        textPainter.layout(maxWidth: constraints.maxWidth);
        _hasOverflow = textPainter.didExceedMaxLines;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.isLink)
              GestureDetector(
                onTap: widget.onLinkTap,
                child: Text(
                  widget.text,
                  style: widget.style?.copyWith(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ) ??
                      AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w500,
                      ),
                  maxLines: _isExpanded ? null : widget.maxLines,
                  overflow: _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                ),
              )
            else
              Text(
                widget.text,
                style: widget.style ??
                    AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                maxLines: _isExpanded ? null : widget.maxLines,
                overflow: _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
              ),
            if (_hasOverflow)
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                child: Padding(
                  padding: EdgeInsets.only(top: 0.5.h),
                  child: Text(
                    _isExpanded ? 'Show less' : 'Show more',
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.primary,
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

class EnrichedMetadataWidget extends StatelessWidget {
  final Map<String, dynamic> contentData;
  final VoidCallback? onMapPressed;
  final VoidCallback? onMenuPressed;
  final VoidCallback? onTicketPressed;
  final VoidCallback? onCalendarPressed;
  final Map<String, dynamic> metadata;

  const EnrichedMetadataWidget({
    super.key,
    required this.contentData,
    this.onMapPressed,
    this.onMenuPressed,
    this.onTicketPressed,
    this.onCalendarPressed,
    required this.metadata,
  });

  String _getCategoryString(dynamic rawCategory) {
    if (rawCategory == null) return 'Miscellaneous';
    if (rawCategory is String) return rawCategory.isNotEmpty ? rawCategory : 'Miscellaneous';
    String categoryStr = rawCategory.toString().split('.').last;
    if (categoryStr.isEmpty) return 'Miscellaneous';
    return categoryStr[0].toUpperCase() + categoryStr.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final String category = _getCategoryString(contentData["category"]);
    final highlights = metadata['highlights'];
    final activities = metadata['activities'];

    final validEntries = metadata.entries.where((entry) {
      final keyLower = entry.key.toString().toLowerCase();
      if (keyLower == 'highlights' || keyLower == 'activities' || keyLower == 'ingredients' || keyLower == 'instructions') return false;
      if (entry.value == null) return false;
      if (entry.value is String && (entry.value as String).isEmpty) return false;
      if (entry.value is List && (entry.value as List).isEmpty) return false;
      return true;
    }).toList();

    if (validEntries.isEmpty &&
        (highlights == null || highlights is! List || highlights.isEmpty) &&
        (activities == null || activities is! Map || activities.isEmpty)) {
      return const Center(
        child: Text(
          'No additional details available.',
          style: TextStyle(fontStyle: FontStyle.italic),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Details section
        if (validEntries.isNotEmpty)
          Container(
            width: double.infinity,
            margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.lightTheme.colorScheme.outline.withAlpha(51),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Details",
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                ListView.builder(
                  itemCount: validEntries.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final entry = validEntries[index];
                    final key = entry.key;
                    final value = entry.value;
                    final String iconName = getIconForKey(key);
                    final String title = formatKey(key);
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == validEntries.length - 1 ? 0 : 1.2.h,
                      ),
                      child: _buildInfoRow(
                        icon: iconName,
                        title: title,
                        value: value,
                        keyName: key,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

        // Highlights section (separate container)
        if (highlights != null && highlights is List && highlights.isNotEmpty)
          Container(
            width: double.infinity,
            margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.lightTheme.colorScheme.outline.withAlpha(51),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Highlights",
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                ...highlights.where((item) => item != null && item.toString().isNotEmpty).map<Widget>((item) => Padding(
                      padding: EdgeInsets.only(bottom: 1.2.h),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.auto_awesome, color: AppTheme.lightTheme.colorScheme.primary, size: 24),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: ExpandableText(
                              text: item.toString().replaceFirst(RegExp(r'^•\s*'), ''),
                              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 2,
                            ),
                          ),
                        ],
                      ),
                    )),
              ],
            ),
          ),

        // Activities section (separate container)
        if (activities != null && activities is Map && activities.isNotEmpty)
          Container(
            width: double.infinity,
            margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
            padding: EdgeInsets.all(4.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.lightTheme.colorScheme.outline.withAlpha(51),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Activities",
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                Wrap(
                  spacing: 2.w,
                  runSpacing: 1.h,
                  children: activities.entries
                      .where((entry) => entry.value == true)
                      .map<Widget>((entry) => Icon(
                            _getActivityIcon(entry.key),
                            color: _getActivityColor(entry.key),
                            size: 32,
                          ))
                      .toList(),
                )
              ],
            ),
          ),

        // Category-specific buttons
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.h),
          child: _buildCategorySpecificButtons(category),
        ),
      ],
    );
  }

  Widget _buildCategorySpecificButtons(String category) {
    switch (category.toLowerCase()) {
      case 'travel':
        if (onMapPressed != null) {
          return _buildActionButton(
            text: "View on Map",
            onPressed: onMapPressed!,
            icon: 'map',
          );
        }
        return const SizedBox.shrink();

      case 'food':
        if (onMenuPressed != null && metadata.containsKey("menuLink") && metadata["menuLink"] != null) {
          return _buildActionButton(
            text: "View Menu",
            onPressed: onMenuPressed!,
            icon: 'restaurant_menu',
          );
        }
        return const SizedBox.shrink();

      case 'events':
        if (onTicketPressed == null && onCalendarPressed == null) {
          return const SizedBox.shrink();
        }
        return Row(
          children: [
            if (onTicketPressed != null)
              Expanded(
                child: _buildActionButton(
                  text: "Get Tickets",
                  onPressed: onTicketPressed!,
                  icon: 'confirmation_number',
                ),
              ),
            if (onTicketPressed != null && onCalendarPressed != null) SizedBox(width: 2.w),
            if (onCalendarPressed != null)
              Expanded(
                child: _buildActionButton(
                  text: "Add to Calendar",
                  onPressed: onCalendarPressed!,
                  icon: 'event',
                ),
              ),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildActionButton({
    required String text,
    required VoidCallback onPressed,
    required String icon,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: CustomIconWidget(
        iconName: icon,
        color: AppTheme.lightTheme.colorScheme.onPrimary,
        size: 18,
      ),
      label: Text(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 2.w),
      ),
    );
  }

  Widget _buildInfoRow({
    required String icon,
    required String title,
    required dynamic value,
    String fallback = "Not available",
    int indentLevel = 0,
    String? keyName,
  }) {
    String displayValue = fallback;
    if (value == null) {
      return const SizedBox.shrink();
    }

    // Special handling for rating
    if ((keyName ?? '').toLowerCase() == 'rating') {
      final double ratingValue = (value is num) ? value.toDouble() : 0.0;
      final int fullStars = ratingValue.floor();
      final bool hasHalfStar = (ratingValue - fullStars) >= 0.5;
      final int emptyStars = 5 - fullStars - (hasHalfStar ? 1 : 0);

      return Padding(
        padding: EdgeInsets.only(left: indentLevel * 16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: icon,
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 24,
            ),
            SizedBox(width: 3.w),
            Text(
              title,
              style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                color: const Color(0xFF1A1A1A),
                fontWeight: FontWeight.bold,
                fontSize: (AppTheme.lightTheme.textTheme.labelMedium?.fontSize ?? 14) + 2,
              ),
            ),
            SizedBox(width: 2.w),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...List.generate(
                  5,
                  (i) {
                    if (ratingValue == 0) {
                      return Icon(Icons.star_border, color: Colors.grey, size: 20);
                    } else if (i < fullStars) {
                      return Icon(Icons.star, color: Colors.amber, size: 20);
                    } else if (i == fullStars && hasHalfStar) {
                      return Icon(Icons.star_half, color: Colors.amber, size: 20);
                    } else {
                      return Icon(Icons.star_border, color: Colors.grey, size: 20);
                    }
                  },
                ),
              ],
            ),
            SizedBox(width: 1.w),
            Text(
              ratingValue == 0 ? '(No Ratings)' : '(${ratingValue.toStringAsFixed(1)})',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    if (value is bool) {
      if (!value) return const SizedBox.shrink();
      // Only show the key (title) and icon, no value
      return Padding(
        padding: EdgeInsets.only(left: indentLevel * 16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: icon,
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 24,
            ),
            SizedBox(width: 3.w),
            Text(
              title,
              style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                color: const Color(0xFF1A1A1A),
                fontWeight: FontWeight.bold,
                fontSize: (AppTheme.lightTheme.textTheme.labelMedium?.fontSize ?? 14) + 2,
              ),
            ),
          ],
        ),
      );
    }

    // Special handling for schedule
    if ((keyName ?? '').toLowerCase() == 'schedule' && value is List) {
      final scheduleList = value.whereType<Map>().toList();
      if (scheduleList.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: EdgeInsets.only(left: indentLevel * 16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomIconWidget(
              iconName: icon,
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 24,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                      color: const Color(0xFF1A1A1A),
                      fontWeight: FontWeight.bold,
                      fontSize: (AppTheme.lightTheme.textTheme.labelMedium?.fontSize ?? 14) + 2,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  ...scheduleList.map((item) {
                    final time = item['time'] ?? '';
                    final activity = item['activity'] ?? '';
                    return Text(
                      '$time : $activity',
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (value is List) {
      if (value.isEmpty) return const SizedBox.shrink();

      // Check if this is a list of location-like objects (with name and mapUrl)
      final locationItems = value.whereType<Map>().where((item) => item.containsKey('name') || item.containsKey('mapUrl')).toList();

      if (locationItems.isNotEmpty) {
        return _buildLocationListRow(
          icon: icon,
          title: title,
          locations: locationItems,
          indentLevel: indentLevel,
        );
      }

      displayValue = value.join(", ");
    } else if (value is Map) {
      // Check if this is a location-like object (with name and mapUrl)
      if (value.containsKey('name') || value.containsKey('mapUrl')) {
        return _buildLocationRow(
          icon: icon,
          title: title,
          location: value,
          indentLevel: indentLevel,
        );
      }

      // Special handling for typeoffood
      if ((keyName ?? '').toLowerCase() == 'typeoffood') {
        final trueKeys = value.entries.where((e) => e.value == true).map((e) => formatKey(e.key)).toList();
        if (trueKeys.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: EdgeInsets.only(left: indentLevel * 16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomIconWidget(
                iconName: icon,
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 24,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                        color: const Color(0xFF1A1A1A),
                        fontWeight: FontWeight.bold,
                        fontSize: (AppTheme.lightTheme.textTheme.labelMedium?.fontSize ?? 14) + 2,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    ExpandableText(
                      text: trueKeys.join(', '),
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }

      final filteredEntries = value.entries.where((e) {
        final v = e.value;
        if (v == null) return false;
        if (v is bool && v == false) return false;
        if (v is List && v.isEmpty) return false;
        if (v is String && v.isEmpty) return false;
        return true;
      }).toList();

      if (filteredEntries.isEmpty) return const SizedBox.shrink();

      return Padding(
        padding: EdgeInsets.only(left: indentLevel * 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CustomIconWidget(
                  iconName: icon,
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 24,
                ),
                SizedBox(width: 3.w),
                Text(
                  title,
                  style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                    color: const Color(0xFF1A1A1A),
                    fontWeight: FontWeight.bold,
                    fontSize: (AppTheme.lightTheme.textTheme.labelMedium?.fontSize ?? 14) + 2,
                  ),
                ),
              ],
            ),
            ...filteredEntries.map((entry) => _buildInfoRow(
                  icon: getIconForKey(entry.key),
                  title: formatKey(entry.key),
                  value: entry.value,
                  indentLevel: indentLevel + 1,
                  keyName: entry.key,
                )),
          ],
        ),
      );
    } else {
      if (value.toString().isEmpty) return const SizedBox.shrink();
      displayValue = value.toString();
    }

    Widget valueWidget;
    // Check for website key and make it clickable
    if ((keyName ?? '').toLowerCase().contains('website') && (Uri.tryParse(displayValue)?.hasAbsolutePath == true || displayValue.startsWith('http'))) {
      valueWidget = ExpandableText(
        text: displayValue,
        style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        maxLines: 2,
        isLink: true,
        onLinkTap: () async {
          final url = Uri.parse(displayValue.startsWith('http') ? displayValue : 'https://$displayValue');
          if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {}
        },
      );
    } else {
      valueWidget = ExpandableText(
        text: displayValue,
        style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        maxLines: 2,
      );
    }

    return Padding(
      padding: EdgeInsets.only(left: indentLevel * 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomIconWidget(
            iconName: icon,
            color: AppTheme.lightTheme.colorScheme.primary,
            size: 24,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                    color: const Color(0xFF1A1A1A),
                    fontWeight: FontWeight.bold,
                    fontSize: (AppTheme.lightTheme.textTheme.labelMedium?.fontSize ?? 14) + 2,
                  ),
                ),
                SizedBox(height: 0.5.h),
                valueWidget,
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build a row for a single location item with name and optional map link
  Widget _buildLocationRow({
    required String icon,
    required String title,
    required Map location,
    int indentLevel = 0,
  }) {
    final name = location['name']?.toString() ?? '';
    final mapUrl = location['mapUrl']?.toString() ?? '';

    return Padding(
      padding: EdgeInsets.only(left: indentLevel * 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomIconWidget(
            iconName: icon,
            color: AppTheme.lightTheme.colorScheme.primary,
            size: 24,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                    color: const Color(0xFF1A1A1A),
                    fontWeight: FontWeight.bold,
                    fontSize: (AppTheme.lightTheme.textTheme.labelMedium?.fontSize ?? 14) + 2,
                  ),
                ),
                SizedBox(height: 0.5.h),
                _buildLocationChip(name: name, mapUrl: mapUrl),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build a row for a list of location items
  Widget _buildLocationListRow({
    required String icon,
    required String title,
    required List<Map> locations,
    int indentLevel = 0,
  }) {
    return Padding(
      padding: EdgeInsets.only(left: indentLevel * 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomIconWidget(
            iconName: icon,
            color: AppTheme.lightTheme.colorScheme.primary,
            size: 24,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                    color: const Color(0xFF1A1A1A),
                    fontWeight: FontWeight.bold,
                    fontSize: (AppTheme.lightTheme.textTheme.labelMedium?.fontSize ?? 14) + 2,
                  ),
                ),
                SizedBox(height: 1.h),
                Wrap(
                  spacing: 2.w,
                  runSpacing: 1.h,
                  children: locations.map((location) {
                    final name = location['name']?.toString() ?? '';
                    final mapUrl = location['mapUrl']?.toString() ?? '';
                    return _buildLocationChip(name: name, mapUrl: mapUrl);
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build a chip widget for a location with name and optional map link
  Widget _buildLocationChip({
    required String name,
    required String mapUrl,
  }) {
    final hasMapUrl = mapUrl.isNotEmpty && (mapUrl.startsWith('http') || mapUrl.startsWith('https'));

    return GestureDetector(
      onTap: hasMapUrl
          ? () async {
              final url = Uri.parse(mapUrl);
              if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {}
            }
          : null,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.8.h),
        decoration: BoxDecoration(
          color: hasMapUrl ? AppTheme.lightTheme.colorScheme.primary.withAlpha(20) : AppTheme.lightTheme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: hasMapUrl ? AppTheme.lightTheme.colorScheme.primary.withAlpha(60) : AppTheme.lightTheme.colorScheme.outline.withAlpha(40),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasMapUrl) ...[
              Icon(
                Icons.location_on,
                size: 16,
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
              SizedBox(width: 1.w),
            ],
            Flexible(
              child: Text(
                name.isNotEmpty ? name : 'View Location',
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: hasMapUrl ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.onSurface,
                ),
              ),
            ),
            if (hasMapUrl) ...[
              SizedBox(width: 1.w),
              Icon(
                Icons.open_in_new,
                size: 14,
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getActivityColor(String key) {
    switch (key) {
      case 'guidedTours':
        return Colors.deepPurple;
      case 'livePerformances':
        return Colors.redAccent;
      case 'exhibitions':
        return Colors.indigo;
      case 'workshops':
        return Colors.teal;
      case 'dining':
        return Colors.orange;
      case 'shopping':
        return Colors.pinkAccent;
      case 'photography':
        return Colors.blueAccent;
      case 'specialEvents':
        return Colors.amber;
      case 'familyActivities':
        return Colors.green;
      case 'culturalExperiences':
        return Colors.cyan;
      default:
        return Colors.grey;
    }
  }

  IconData _getActivityIcon(String key) {
    switch (key) {
      case 'guidedTours':
        return Icons.tour;
      case 'livePerformances':
        return Icons.music_note;
      case 'exhibitions':
        return Icons.museum;
      case 'workshops':
        return Icons.handyman;
      case 'dining':
        return Icons.restaurant;
      case 'shopping':
        return Icons.shopping_bag;
      case 'photography':
        return Icons.camera_alt;
      case 'specialEvents':
        return Icons.celebration;
      case 'familyActivities':
        return Icons.family_restroom;
      case 'culturalExperiences':
        return Icons.public;
      default:
        return Icons.local_activity;
    }
  }
}
