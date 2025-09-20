import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/app_export.dart';
import '../../../icon_mapper.dart';
import '../../../key_formatter.dart';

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
      if (entry.key == 'highlights' || entry.key == 'activities') return false;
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
                      padding: EdgeInsets.only(bottom: 1.2.h),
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
                      padding: EdgeInsets.only(bottom: 0.5.h, left: 2.w),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("• ", style: TextStyle(fontSize: 16)),
                          Expanded(
                            child: Text(
                              item.toString(),
                              style: AppTheme.lightTheme.textTheme.bodyMedium,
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
                  spacing: 1.w,
                  runSpacing: 1.h,
                  children: activities.entries
                      .where((entry) => entry.value == true)
                      .map<Widget>((entry) => Theme(
                            data: Theme.of(context).copyWith(
                              chipTheme: Theme.of(context).chipTheme.copyWith(
                                    backgroundColor: _getActivityColor(entry.key),
                                    labelStyle: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                            ),
                            child: Chip(
                              label: Text(formatKey(entry.key)),
                              backgroundColor: _getActivityColor(entry.key),
                            ),
                          ))
                      .toList(),
                )
              ],
            ),
          ),

        // Category-specific buttons
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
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
    } else if (value is bool) {
      if (!value) return const SizedBox.shrink();
      displayValue = "Yes";
    } else if (value is List) {
      if (value.isEmpty) return const SizedBox.shrink();
      displayValue = value.join(", ");
    } else if (value is Map) {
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
                  size: 20,
                ),
                SizedBox(width: 3.w),
                Text(
                  title,
                  style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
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
      valueWidget = GestureDetector(
        onTap: () async {
          final url = Uri.parse(displayValue.startsWith('http') ? displayValue : 'https://$displayValue');
          if (await canLaunchUrl(url)) {
            await launchUrl(url, mode: LaunchMode.externalApplication);
          }
        },
        child: Text(
          displayValue,
          style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
            color: Colors.blue,
            decoration: TextDecoration.underline,
            fontWeight: FontWeight.w500,
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
      );
    } else {
      valueWidget = Text(
        displayValue,
        style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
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
            size: 20,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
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

  Color _getActivityColor(String key) {
    switch (key) {
      case 'guidedTours':
        return Colors.deepPurple; // Guided tours
      case 'livePerformances':
        return Colors.redAccent; // Concerts, shows, or live performances
      case 'exhibitions':
        return Colors.indigo; // Exhibitions
      case 'workshops':
        return Colors.teal; // Workshops
      case 'dining':
        return Colors.orange; // On-site dining
      case 'shopping':
        return Colors.pinkAccent; // Shopping
      case 'photography':
        return Colors.lightGreen; // Photography
      case 'specialEvents':
        return Colors.amber; // Special events
      case 'familyActivities':
        return Colors.green; // Family activities
      case 'culturalExperiences':
        return Colors.cyan; // Cultural experiences
      default:
        return Colors.grey;
    }
  }
}
