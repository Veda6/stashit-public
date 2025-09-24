import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class FilterBottomSheet extends StatefulWidget {
  final List<String> selectedCategories;
  final DateTimeRange? selectedDateRange;
  final String? selectedLocation;
  final double? locationRadius;
  final List<String> selectedTags;
  final Function(List<String>) onCategoriesChanged;
  final Function(DateTimeRange?) onDateRangeChanged;
  final Function(String?, double?) onLocationChanged;
  final Function(List<String>) onTagsChanged;
  final Function() onApplyFilters;
  final Function() onResetFilters;

  const FilterBottomSheet({
    Key? key,
    required this.selectedCategories,
    required this.selectedDateRange,
    required this.selectedLocation,
    required this.locationRadius,
    required this.selectedTags,
    required this.onCategoriesChanged,
    required this.onDateRangeChanged,
    required this.onLocationChanged,
    required this.onTagsChanged,
    required this.onApplyFilters,
    required this.onResetFilters,
  }) : super(key: key);

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  final List<String> categories = [
    'Travel',
    'Food',
    'Events',
    'Education',
    'Miscellaneous'
  ];
  final List<String> availableTags = [
    'Important',
    'Favorites',
    'To Visit',
    'Recipes',
    'Learning',
    'Weekend Plans'
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80.h,
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 2.h),
            width: 12.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.outline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Content',
                  style: AppTheme.lightTheme.textTheme.headlineSmall,
                ),
                TextButton(
                  onPressed: widget.onResetFilters,
                  child: Text(
                    'Reset',
                    style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Categories Section
                  _buildSectionHeader('Categories'),
                  SizedBox(height: 2.h),
                  Wrap(
                    spacing: 2.w,
                    runSpacing: 1.h,
                    children: categories
                        .map((category) => FilterChip(
                              label: Text(category),
                              selected:
                                  widget.selectedCategories.contains(category),
                              onSelected: (selected) {
                                List<String> updatedCategories =
                                    List.from(widget.selectedCategories);
                                if (selected) {
                                  updatedCategories.add(category);
                                } else {
                                  updatedCategories.remove(category);
                                }
                                widget.onCategoriesChanged(updatedCategories);
                              },
                              selectedColor: AppTheme
                                  .lightTheme.colorScheme.primaryContainer,
                              checkmarkColor:
                                  AppTheme.lightTheme.colorScheme.primary,
                            ))
                        .toList(),
                  ),

                  SizedBox(height: 3.h),

                  // Date Range Section
                  _buildSectionHeader('Date Range'),
                  SizedBox(height: 2.h),
                  GestureDetector(
                    onTap: () async {
                      final DateTimeRange? picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                        initialDateRange: widget.selectedDateRange,
                      );
                      if (picked != null) {
                        widget.onDateRangeChanged(picked);
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: AppTheme.lightTheme.colorScheme.outline),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'calendar_today',
                            color: AppTheme.lightTheme.colorScheme.primary,
                            size: 20,
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: Text(
                              widget.selectedDateRange != null
                                  ? '${_formatDate(widget.selectedDateRange!.start)} - ${_formatDate(widget.selectedDateRange!.end)}'
                                  : 'Select date range',
                              style: AppTheme.lightTheme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 3.h),

                  // Location Section
                  _buildSectionHeader('Location'),
                  SizedBox(height: 2.h),
                  GestureDetector(
                    onTap: () {
                      // Location picker implementation would go here
                      _showLocationPicker();
                    },
                    child: Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: AppTheme.lightTheme.colorScheme.outline),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'location_on',
                            color: AppTheme.lightTheme.colorScheme.primary,
                            size: 20,
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: Text(
                              widget.selectedLocation ?? 'Select location',
                              style: AppTheme.lightTheme.textTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (widget.selectedLocation != null) ...[
                    SizedBox(height: 2.h),
                    Text(
                      'Radius: ${widget.locationRadius?.toInt() ?? 10} km',
                      style: AppTheme.lightTheme.textTheme.bodySmall,
                    ),
                    Slider(
                      value: widget.locationRadius ?? 10.0,
                      min: 1.0,
                      max: 100.0,
                      divisions: 99,
                      onChanged: (value) {
                        widget.onLocationChanged(
                            widget.selectedLocation, value);
                      },
                    ),
                  ],

                  SizedBox(height: 3.h),

                  // Tags Section
                  _buildSectionHeader('Tags'),
                  SizedBox(height: 2.h),
                  Wrap(
                    spacing: 2.w,
                    runSpacing: 1.h,
                    children: availableTags
                        .map((tag) => FilterChip(
                              label: Text(tag),
                              selected: widget.selectedTags.contains(tag),
                              onSelected: (selected) {
                                List<String> updatedTags =
                                    List.from(widget.selectedTags);
                                if (selected) {
                                  updatedTags.add(tag);
                                } else {
                                  updatedTags.remove(tag);
                                }
                                widget.onTagsChanged(updatedTags);
                              },
                              selectedColor: AppTheme
                                  .lightTheme.colorScheme.primaryContainer,
                              checkmarkColor:
                                  AppTheme.lightTheme.colorScheme.primary,
                            ))
                        .toList(),
                  ),

                  SizedBox(height: 4.h),
                ],
              ),
            ),
          ),

          // Apply Button
          Container(
            padding: EdgeInsets.all(4.w),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: widget.onApplyFilters,
                child: Text('Apply Filters'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  void _showLocationPicker() {
    // Mock location selection
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Location'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('Current Location'),
              leading: CustomIconWidget(
                iconName: 'my_location',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 20,
              ),
              onTap: () {
                widget.onLocationChanged('Current Location', 10.0);
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
            ),
            ListTile(
              title: Text('New York, NY'),
              leading: CustomIconWidget(
                iconName: 'location_city',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 20,
              ),
              onTap: () {
                widget.onLocationChanged('New York, NY', 25.0);
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
            ),
            ListTile(
              title: Text('San Francisco, CA'),
              leading: CustomIconWidget(
                iconName: 'location_city',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 20,
              ),
              onTap: () {
                widget.onLocationChanged('San Francisco, CA', 15.0);
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
