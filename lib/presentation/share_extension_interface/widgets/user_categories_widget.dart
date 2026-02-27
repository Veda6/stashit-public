// lib/presentation/share_extension_interface/widgets/user_categories_widget.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Widget for selecting/creating personal user categories.
/// Persists user's custom categories to SharedPreferences for future suggestions.
class UserCategoriesWidget extends StatefulWidget {
  final List<String> selectedCategories;
  final ValueChanged<List<String>> onCategoriesChanged;
  final String? sourceUrl; // For smart suggestions based on URL

  const UserCategoriesWidget({
    super.key,
    required this.selectedCategories,
    required this.onCategoriesChanged,
    this.sourceUrl,
  });

  @override
  State<UserCategoriesWidget> createState() => _UserCategoriesWidgetState();
}

class _UserCategoriesWidgetState extends State<UserCategoriesWidget> {
  final TextEditingController _customController = TextEditingController();
  bool _showCustomInput = false;
  List<String> _allUserCategories = [];
  List<String> _suggestedCategories = [];
  bool _loaded = false;

  static const String _storageKey = 'user_categories_history';
  static const int _maxHistory = 30;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  @override
  void dispose() {
    _customController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_storageKey) ?? [];
    setState(() {
      _allUserCategories = stored;
      _suggestedCategories = _getSuggestions();
      _loaded = true;
    });
  }

  Future<void> _persistCategories() async {
    final prefs = await SharedPreferences.getInstance();
    // Keep only the most recent categories
    if (_allUserCategories.length > _maxHistory) {
      _allUserCategories = _allUserCategories.sublist(_allUserCategories.length - _maxHistory);
    }
    await prefs.setStringList(_storageKey, _allUserCategories);
  }

  List<String> _getSuggestions() {
    // Count frequency of each category and sort by most used
    final frequency = <String, int>{};
    for (final cat in _allUserCategories) {
      frequency[cat] = (frequency[cat] ?? 0) + 1;
    }
    // Get unique sorted by frequency (descending)
    final sorted = frequency.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.map((e) => e.key).take(10).toList();
  }

  void _toggleCategory(String category) {
    HapticFeedback.selectionClick();
    final updated = List<String>.from(widget.selectedCategories);
    if (updated.contains(category)) {
      updated.remove(category);
    } else {
      updated.add(category);
    }
    widget.onCategoriesChanged(updated);
  }

  void _addCustomCategory() {
    final text = _customController.text.trim();
    if (text.isEmpty) return;
    HapticFeedback.lightImpact();

    // Add to all categories history
    if (!_allUserCategories.contains(text)) {
      _allUserCategories.add(text);
      _persistCategories();
    }

    // Add to selected
    final updated = List<String>.from(widget.selectedCategories);
    if (!updated.contains(text)) {
      updated.add(text);
    }
    widget.onCategoriesChanged(updated);

    _customController.clear();
    setState(() {
      _showCustomInput = false;
      _suggestedCategories = _getSuggestions();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
          children: [
            Icon(
              Icons.folder_outlined,
              size: 16,
              color: AppTheme.lightTheme.colorScheme.primary,
            ),
            SizedBox(width: 1.5.w),
            Text(
              'Your Collection',
              style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            Text(
              'Optional',
              style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                color: AppTheme.textSecondaryLight,
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),

        // Category chips
        Wrap(
          spacing: 2.w,
          runSpacing: 1.h,
          children: [
            // Show suggested/history categories
            ..._suggestedCategories.map((cat) => _buildChip(cat)),

            // Show any selected categories not in suggestions
            ...widget.selectedCategories
                .where((cat) => !_suggestedCategories.contains(cat))
                .map((cat) => _buildChip(cat)),

            // Add new button
            GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _showCustomInput = !_showCustomInput);
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.7.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.textSecondaryLight.withValues(alpha: 0.4),
                    width: 1,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add, size: 14, color: AppTheme.textSecondaryLight),
                    SizedBox(width: 1.w),
                    Text(
                      'New',
                      style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                        color: AppTheme.textSecondaryLight,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        // Custom input field
        if (_showCustomInput) ...[
          SizedBox(height: 1.h),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 36,
                  child: TextField(
                    controller: _customController,
                    autofocus: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _addCustomCategory(),
                    style: AppTheme.lightTheme.textTheme.bodySmall,
                    decoration: InputDecoration(
                      hintText: 'e.g., Date Night, Work Lunch...',
                      hintStyle: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondaryLight.withValues(alpha: 0.5),
                      ),
                      contentPadding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0),
                      filled: true,
                      fillColor: AppTheme.surfaceLight,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppTheme.borderLight),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppTheme.borderLight),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: AppTheme.lightTheme.colorScheme.primary),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              GestureDetector(
                onTap: _addCustomCategory,
                child: Container(
                  height: 36,
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      'Add',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    ),
    );
  }

  Widget _buildChip(String category) {
    final isSelected = widget.selectedCategories.contains(category);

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
      onSelected: (_) => _toggleCategory(category),
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      selectedColor: AppTheme.lightTheme.colorScheme.primary,
      checkmarkColor: Colors.white,
      showCheckmark: false,
      labelStyle: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
        color: isSelected ? Colors.white : AppTheme.lightTheme.colorScheme.onSurface,
        fontWeight: FontWeight.w600,
        fontSize: 14.5.sp,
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
      case 'recipes':
        return 'restaurant_menu';
      case 'music':
        return 'music_note';
      case 'sports':
        return 'sports_soccer';
      case 'fitness':
        return 'fitness_center';
      case 'health':
        return 'health_and_safety';
      case 'technology':
        return 'computer';
      case 'finance':
        return 'attach_money';
      case 'movies':
        return 'movie';
      case 'books':
        return 'menu_book';
      case 'nature':
        return 'park';
      case 'comedy':
        return 'sentiment_very_satisfied';
      case 'fashion':
        return 'checkroom';
      case 'gaming':
        return 'sports_esports';
      case 'diy':
        return 'build';
      case 'art':
        return 'palette';
      default:
        return 'folder_outlined';
    }
  }
}

