import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CategoryFilterWidget extends StatelessWidget {
  final List<String> categories;
  final List<String> selectedCategories;
  final Function(String) onCategoryToggle;

  const CategoryFilterWidget({
    Key? key,
    required this.categories,
    required this.selectedCategories,
    required this.onCategoryToggle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showCategoryOptions(context),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(25),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.filter_list_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Categories',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_up_rounded,
                  size: 20,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
          // Red indicator dot with count when categories are selected
          if (selectedCategories.isNotEmpty)
            Positioned(
              top: -6,
              right: -6,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Text(
                  '${selectedCategories.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showCategoryOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          width: double.infinity,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.75,
          ),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.colorScheme.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: EdgeInsets.only(top: 2.h),
                width: 12.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.outline,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(4.w),
                child: Text(
                  'Filter by Category',
                  style: AppTheme.lightTheme.textTheme.titleMedium,
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      spacing: 2.w,
                      runSpacing: 1.h,
                      children: categories.map((category) {
                        final isSelected = selectedCategories.contains(category);
                        return FilterChip(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomIconWidget(
                                iconName: _getCategoryIcon(category),
                                color: isSelected ? Colors.white : AppTheme.lightTheme.colorScheme.primary,
                                size: 16,
                              ),
                              SizedBox(width: 1.w),
                              Text(category),
                            ],
                          ),
                          selected: isSelected,
                          onSelected: (_) {
                            onCategoryToggle(category);
                            setModalState(() {});
                          },
                          backgroundColor: AppTheme.lightTheme.colorScheme.surface,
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
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }

  String _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'travel':
        return 'flight';
      case 'food':
        return 'restaurant';
      case 'events':
        return 'event';
      case 'education':
        return 'school';
      case 'all':
        return 'apps';
      case 'technology':
        return 'devices';
      case 'music':
        return 'music_note';
      case 'sports':
        return 'sports_soccer';
      case 'movies':
        return 'movie';
      case 'nature':
        return 'park';
      case 'recipes':
      case 'recipe':
        return 'restaurant_menu';
      case 'business':
        return 'business';
      case 'finance':
        return 'account_balance';
      case 'history':
        return 'history_edu';
      case 'science':
        return 'science';
      case 'art':
        return 'palette';
      case 'culture':
        return 'theater_comedy';
      case 'diy':
        return 'build';
      default:
        return 'bookmark';
    }
  }
}
