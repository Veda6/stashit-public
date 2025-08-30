import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SortOptionsWidget extends StatelessWidget {
  final String selectedSort;
  final Function(String) onSortChanged;

  const SortOptionsWidget({
    Key? key,
    required this.selectedSort,
    required this.onSortChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: () => _showSortOptions(context),
      icon: CustomIconWidget(
        iconName: 'sort',
        color: Colors.white,
        size: 20,
      ),
      label: Text(
        _getSortLabel(selectedSort),
        style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
          color: Colors.white,
        ),
      ),
      backgroundColor: AppTheme.lightTheme.colorScheme.primary,
    );
  }

  void _showSortOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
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
                'Sort by',
                style: AppTheme.lightTheme.textTheme.titleMedium,
              ),
            ),
            _buildSortOption(
              context,
              'relevance',
              'Relevance',
              'Most relevant to your search',
              'trending_up',
            ),
            _buildSortOption(
              context,
              'date_saved',
              'Date Saved',
              'Recently saved first',
              'schedule',
            ),
            _buildSortOption(
              context,
              'date_created',
              'Date Created',
              'Newest content first',
              'new_releases',
            ),
            _buildSortOption(
              context,
              'location',
              'Location Distance',
              'Closest to you first',
              'near_me',
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Widget _buildSortOption(
    BuildContext context,
    String value,
    String title,
    String subtitle,
    String iconName,
  ) {
    final isSelected = selectedSort == value;

    return ListTile(
      leading: CustomIconWidget(
        iconName: iconName,
        color: isSelected
            ? AppTheme.lightTheme.colorScheme.primary
            : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
        size: 24,
      ),
      title: Text(
        title,
        style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
          color: isSelected
              ? AppTheme.lightTheme.colorScheme.primary
              : AppTheme.lightTheme.colorScheme.onSurface,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: isSelected
          ? CustomIconWidget(
              iconName: 'check',
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 20,
            )
          : null,
      onTap: () {
        onSortChanged(value);
        Navigator.pop(context);
      },
    );
  }

  String _getSortLabel(String sortValue) {
    switch (sortValue) {
      case 'relevance':
        return 'Relevance';
      case 'date_saved':
        return 'Date Saved';
      case 'date_created':
        return 'Date Created';
      case 'location':
        return 'Distance';
      default:
        return 'Sort';
    }
  }
}
