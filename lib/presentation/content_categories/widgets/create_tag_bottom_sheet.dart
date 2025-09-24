import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CreateTagBottomSheet extends StatefulWidget {
  final Function(String tagName, Color tagColor) onCreateTag;

  const CreateTagBottomSheet({
    Key? key,
    required this.onCreateTag,
  }) : super(key: key);

  @override
  State<CreateTagBottomSheet> createState() => _CreateTagBottomSheetState();
}

class _CreateTagBottomSheetState extends State<CreateTagBottomSheet> {
  final TextEditingController _tagNameController = TextEditingController();
  Color _selectedColor = AppTheme.primaryLight;

  final List<Color> _availableColors = [
    AppTheme.primaryLight,
    AppTheme.successLight,
    AppTheme.warningLight,
    AppTheme.errorLight,
    const Color(0xFF8B5CF6), // Purple
    const Color(0xFFEC4899), // Pink
    const Color(0xFF06B6D4), // Cyan
    const Color(0xFF84CC16), // Lime
    const Color(0xFFF97316), // Orange
    const Color(0xFF6366F1), // Indigo
  ];

  @override
  void dispose() {
    _tagNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: isDark ? AppTheme.borderDark : AppTheme.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          SizedBox(height: 2.h),
          // Header
          Text(
            'Create Custom Tag',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppTheme.textPrimaryDark
                      : AppTheme.textPrimaryLight,
                ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Create a custom tag to organize your content',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isDark
                      ? AppTheme.textSecondaryDark
                      : AppTheme.textSecondaryLight,
                ),
          ),
          SizedBox(height: 3.h),
          // Tag name input
          Text(
            'Tag Name',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: isDark
                      ? AppTheme.textPrimaryDark
                      : AppTheme.textPrimaryLight,
                  fontWeight: FontWeight.w500,
                ),
          ),
          SizedBox(height: 1.h),
          TextField(
            controller: _tagNameController,
            decoration: InputDecoration(
              hintText: 'Enter tag name',
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: Container(
                  width: 4.w,
                  height: 4.w,
                  decoration: BoxDecoration(
                    color: _selectedColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
            textCapitalization: TextCapitalization.words,
            maxLength: 20,
          ),
          SizedBox(height: 2.h),
          // Color picker
          Text(
            'Choose Color',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: isDark
                      ? AppTheme.textPrimaryDark
                      : AppTheme.textPrimaryLight,
                  fontWeight: FontWeight.w500,
                ),
          ),
          SizedBox(height: 1.h),
          Wrap(
            spacing: 3.w,
            runSpacing: 1.h,
            children: _availableColors
                .map((color) => GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedColor = color;
                        });
                      },
                      child: Container(
                        width: 12.w,
                        height: 12.w,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: _selectedColor == color
                              ? Border.all(
                                  color: isDark
                                      ? AppTheme.textPrimaryDark
                                      : AppTheme.textPrimaryLight,
                                  width: 3,
                                )
                              : null,
                        ),
                        child: _selectedColor == color
                            ? Center(
                                child: CustomIconWidget(
                                  iconName: 'check',
                                  size: 20,
                                  color: Colors.white,
                                ),
                              )
                            : null,
                      ),
                    ))
                .toList(),
          ),
          SizedBox(height: 3.h),
          // Action buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: ElevatedButton(
                  onPressed: _tagNameController.text.trim().isEmpty
                      ? null
                      : () {
                          widget.onCreateTag(
                              _tagNameController.text.trim(), _selectedColor);
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          }
                        },
                  child: const Text('Create Tag'),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }
}
