import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import 'package:smartsave/services/api_service.dart'; // <-- Added import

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
  final List<String> allTags;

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
    required this.allTags, // <-- NEW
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

  DateTimeRange? _dateRange;

  // --- Added for Task 1 ---
  final ApiService _apiService = ApiService();
  List<String> _cities = [];
  bool _isLoadingCities = false;
  String? _citiesError;

  // --- NEW: Tag pagination state ---
  int _tagPage = 0;
  static const int _tagsPerPage = 10;
  List<String> _visibleTags = []; // Accumulated tags
  // --- NEW: Local state for selected tags ---
  late List<String> _selectedTags;


  @override
  void initState() {
    super.initState();
    _dateRange = widget.selectedDateRange;
    // Initialize with first page of tags
    _visibleTags = widget.allTags.take(_tagsPerPage).toList();
    // --- NEW: Initialize local selected tags from widget prop ---
    _selectedTags = List<String>.from(widget.selectedTags);
  }

  @override
  Widget build(BuildContext context) {// --- NEW: Get paginated tags from allTags ---
    final List<String> paginatedTags = widget.allTags
        .skip(_tagPage * _tagsPerPage)
        .take(_tagsPerPage)
        .toList();

    final bool hasMoreTags =
        (_tagPage + 1) * _tagsPerPage < widget.allTags.length;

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
                  onPressed: () {
                    // --- NEW: Reset local selected tags as well ---
                    setState(() {
                      _selectedTags.clear();
                    });
                    widget.onResetFilters();
                  },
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
                        setState(() {
                          _dateRange = picked;
                        });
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
                    onTap: _showLocationPicker, // <-- Changed to use the new method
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

                  // --- TAGS Section (scrollable, accumulates tags) ---
                  _buildSectionHeader('Tags'),
                  SizedBox(height: 2.h),
                  Container(
                    constraints: BoxConstraints(
                      maxHeight: 20.h,
                    ),
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 2.w,
                        runSpacing: 1.h,
                        children: _visibleTags
                            .map((tag) => _buildTagChip(tag))
                            .toList(),
                      ),
                    ),
                  ),
                  // --- Show More button ---
                  if (hasMoreTags)
                    Padding(
                      padding: EdgeInsets.only(top: 2.h),
                      child: Center(
                        child: TextButton(
                          onPressed: () {
                            setState(() {
                              // Append next page of tags
                              final nextTags = widget.allTags
                                  .skip(_visibleTags.length)
                                  .take(_tagsPerPage)
                                  .toList();
                              _visibleTags.addAll(nextTags);
                            });
                          },
                          child: Text('Show More'),
                        ),
                      ),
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
                onPressed: () {
                  // --- NEW: Pass local selected tags to parent callback ---
                  widget.onTagsChanged(_selectedTags);
                  widget.onApplyFilters();
                },
                child: Text('Apply Filters'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- Tag chip styled like content_detail_view.dart ---
  Widget _buildTagChip(String tag) {
    // --- CHANGED: Use local _selectedTags for selection/highlight ---
    final bool selected = _selectedTags.contains(tag);
    return GestureDetector(
      onTap: () {
        setState(() {
          if (selected) {
            _selectedTags.remove(tag);
          } else {
            _selectedTags.add(tag);
          }
        });
        // --- CHANGED: Notify parent immediately after selection ---
        widget.onTagsChanged(List<String>.from(_selectedTags));
      },
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 0.5.h),
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.lightTheme.colorScheme.primaryContainer
              : AppTheme.lightTheme.colorScheme.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.outline,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              tag,
              style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                color: selected
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            if (selected)
              Padding(
                padding: EdgeInsets.only(left: 1.w),
                child: Icon(
                  Icons.check,
                  size: 16,
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
              ),
          ],
        ),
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

  // --- Task 1: Updated _showLocationPicker to use getCities() ---
  Future<void> _showLocationPicker() async {
    setState(() {
      _isLoadingCities = true;
      _citiesError = null;
    });

    try {
      final cities = await _apiService.getCities();
      setState(() {
        _cities = cities;
        _isLoadingCities = false;
      });
    } catch (e) {
      setState(() {
        _citiesError = 'Failed to load cities';
        _isLoadingCities = false;
      });
    }

    // Show dialog with cities
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Location'),
        content: _isLoadingCities
            ? Center(child: CircularProgressIndicator())
            : _citiesError != null
            ? Text(_citiesError!)
            : SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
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
                  Navigator.of(context).pop();
                },
              ),
              ..._cities.map((city) => ListTile(
                title: Text(city),
                leading: CustomIconWidget(
                  iconName: 'location_city',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 20,
                ),
                onTap: () {
                  widget.onLocationChanged(city, 10.0);
                  Navigator.of(context).pop();
                },
              )),
            ],
          ),
        ),
      ),
    );
  }

}