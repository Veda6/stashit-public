import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

// ==== change start ====
import '../../../services/api_service.dart';
import 'package:fluttertoast/fluttertoast.dart';
// ==== change end ====

class TagsSectionWidget extends StatefulWidget {
  final List<String> tags;
  final Function(List<String>) onTagsChanged;
  final String contentId;

  const TagsSectionWidget({super.key, required this.tags, required this.onTagsChanged, required this.contentId});

  @override
  State<TagsSectionWidget> createState() => _TagsSectionWidgetState();
}

class _TagsSectionWidgetState extends State<TagsSectionWidget> {
  late List<String> _currentTags;
  final TextEditingController _tagController = TextEditingController();
  final ApiService _apiService = ApiService();
  bool _isUpdating = false;

  @override
  void didUpdateWidget(covariant TagsSectionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tags.join(',') != oldWidget.tags.join(',')) {
      _currentTags = List.from(widget.tags);
    }
  }

  Future<void> _updateTags(List<String> tags) async {
    setState(() {
      _isUpdating = true;
    });
    try {
      await _apiService.updateMediaContent(widget.contentId, {"tags": tags});
      Fluttertoast.showToast(msg: "Tags updated successfully");
      if (tags.join(',') != widget.tags.join(',')) {
        widget.onTagsChanged(tags);
      }
    } catch (e) {
      Fluttertoast.showToast(msg: "Failed to update tags");
    } finally {
      setState(() {
        _isUpdating = false;
      });
    }
  }
  // ==== change end ====

  @override
  void initState() {
    super.initState();
    _currentTags = List.from(widget.tags);
  }

  @override
  void dispose() {
    _tagController.dispose();
    super.dispose();
  }

  void _addTag(String tag) async {
    if (tag.isNotEmpty && !_currentTags.contains(tag)) {
      setState(() {
        _currentTags.add(tag);
      });
      _tagController.clear();
      await _updateTags(_currentTags); // Only call onTagsChanged inside _updateTags
    } else {
      Fluttertoast.showToast(msg: "Tag is empty or already exists");
    }
  }

  void _removeTag(String tag) async {
    setState(() {
      _currentTags.remove(tag);
    });
    await _updateTags(_currentTags); // Only call onTagsChanged inside _updateTags
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'local_offer',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 20,
              ),
              SizedBox(width: 2.w),
              Text(
                "Tags",
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (_isUpdating)
                Padding(
                  padding: EdgeInsets.only(left: 2.w),
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
            ],
          ),
          SizedBox(height: 2.h),
          if (_currentTags.isNotEmpty) ...[
            Wrap(
              spacing: 2.w,
              runSpacing: 1.h,
              children: _currentTags.map((tag) => _buildTagChip(tag)).toList(),
            ),
            SizedBox(height: 2.h),
          ],
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _tagController,
                  decoration: InputDecoration(
                    hintText: "Add a tag...",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
                      ),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 3.w,
                      vertical: 1.h,
                    ),
                  ),
                  onSubmitted: _addTag,
                ),
              ),
              SizedBox(width: 2.w),
              GestureDetector(
                onTap: () => _addTag(_tagController.text.trim()),
                child: Container(
                  width: 12.w,
                  height: 5.h,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: CustomIconWidget(
                      iconName: 'add',
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTagChip(String tag) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            tag,
            style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(width: 1.w),
          GestureDetector(
            onTap: () => _removeTag(tag),
            child: CustomIconWidget(
              iconName: 'close',
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 14,
            ),
          ),
        ],
      ),
    );
  }
}
