import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CategoryPreferencesSection extends StatefulWidget {
  final Map<String, bool> categoryToggles;
  final Map<String, String> categoryFrequencies;
  final Function(String, bool) onCategoryToggle;
  final Function(String, String) onFrequencyChange;

  const CategoryPreferencesSection({
    super.key,
    required this.categoryToggles,
    required this.categoryFrequencies,
    required this.onCategoryToggle,
    required this.onFrequencyChange,
  });

  @override
  State<CategoryPreferencesSection> createState() =>
      _CategoryPreferencesSectionState();
}

class _CategoryPreferencesSectionState
    extends State<CategoryPreferencesSection> {
  final List<Map<String, dynamic>> _categories = [
    {
      'name': 'Travel',
      'icon': 'flight',
      'description': 'Travel destinations, tips, and experiences',
    },
    {
      'name': 'Food',
      'icon': 'restaurant',
      'description': 'Restaurants, recipes, and food recommendations',
    },
    {
      'name': 'Events',
      'icon': 'event',
      'description': 'Concerts, festivals, and local events',
    },
    {
      'name': 'Education',
      'icon': 'school',
      'description': 'Learning resources and educational content',
    },
    {
      'name': 'Miscellaneous',
      'icon': 'category',
      'description': 'Other interesting content and discoveries',
    },
  ];

  final List<String> _frequencies = [
    'Immediate',
    'Daily Digest',
    'Weekly Summary',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.getBorderColor(
              Theme.of(context).brightness == Brightness.light),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'tune',
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
              SizedBox(width: 3.w),
              Text(
                'Category Preferences',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          ..._categories
              .map((category) => _buildCategoryOption(category))
              .toList(),
        ],
      ),
    );
  }

  Widget _buildCategoryOption(Map<String, dynamic> category) {
    final String categoryName = category['name'] as String;
    final bool isEnabled = widget.categoryToggles[categoryName] ?? true;
    final String frequency =
        widget.categoryFrequencies[categoryName] ?? 'Daily Digest';

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      child: Column(
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: category['icon'] as String,
                color: isEnabled
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.4),
                size: 20,
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      categoryName,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: isEnabled
                                ? Theme.of(context).colorScheme.onSurface
                                : Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.6),
                          ),
                    ),
                    Text(
                      category['description'] as String,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.7),
                          ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isEnabled,
                onChanged: (value) =>
                    widget.onCategoryToggle(categoryName, value),
              ),
            ],
          ),
          if (isEnabled) ...[
            SizedBox(height: 1.h),
            Padding(
              padding: EdgeInsets.only(left: 8.w),
              child: Row(
                children: [
                  Text(
                    'Frequency: ',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                          horizontal: 3.w, vertical: 0.5.h),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppTheme.getBorderColor(
                              Theme.of(context).brightness == Brightness.light),
                          width: 1,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: frequency,
                          isExpanded: true,
                          icon: CustomIconWidget(
                            iconName: 'keyboard_arrow_down',
                            color: Theme.of(context).colorScheme.onSurface,
                            size: 20,
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                          items: _frequencies.map((String freq) {
                            return DropdownMenuItem<String>(
                              value: freq,
                              child: Text(freq),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            if (newValue != null) {
                              widget.onFrequencyChange(categoryName, newValue);
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
