// lib/presentation/explore_map/widgets/map_category_filter_widget.dart

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class MapCategoryFilterWidget extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final Function(String) onCategoryChanged;

  const MapCategoryFilterWidget({
    Key? key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategoryChanged,
  }) : super(key: key);

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'all':
        return Icons.apps;
      case 'food':
        return Icons.restaurant;
      case 'travel':
        return Icons.flight;
      case 'events':
        return Icons.event;
      case 'education':
        return Icons.school;
      case 'recipes':
        return Icons.restaurant_menu;
      case 'music':
        return Icons.music_note;
      case 'sports':
        return Icons.sports_soccer;
      default:
        return Icons.bookmark;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 6.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 4.w),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategory == category;

          return Padding(
            padding: EdgeInsets.only(right: 2.w),
            child: FilterChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getCategoryIcon(category),
                    size: 16,
                    color: isSelected ? Colors.white : AppTheme.lightTheme.colorScheme.primary,
                  ),
                  SizedBox(width: 1.w),
                  Text(category),
                ],
              ),
              selected: isSelected,
              onSelected: (_) => onCategoryChanged(category),
              backgroundColor: Colors.white,
              selectedColor: AppTheme.lightTheme.colorScheme.primary,
              checkmarkColor: Colors.white,
              showCheckmark: false,
              labelStyle: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                color: isSelected ? Colors.white : AppTheme.lightTheme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
              side: BorderSide(
                color: isSelected ? AppTheme.lightTheme.colorScheme.primary : AppTheme.getBorderColor(true),
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 2,
              shadowColor: Colors.black.withValues(alpha: 0.1),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              visualDensity: VisualDensity.compact,
            ),
          );
        },
      ),
    );
  }
}
