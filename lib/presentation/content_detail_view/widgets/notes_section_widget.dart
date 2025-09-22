import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class NotesSectionWidget extends StatefulWidget {
  final String? initialNote;
  final Function(String) onNoteChanged;

  const NotesSectionWidget({
    super.key,
    this.initialNote,
    required this.onNoteChanged,
  });

  @override
  State<NotesSectionWidget> createState() => _NotesSectionWidgetState();
}

class _NotesSectionWidgetState extends State<NotesSectionWidget> {
  late final TextEditingController _noteController;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.initialNote ?? "");
  }

  @override
  void didUpdateWidget(covariant NotesSectionWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialNote != oldWidget.initialNote) {
      _noteController.text = widget.initialNote ?? "";
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _toggleEditing() {
    setState(() {
      _isEditing = !_isEditing;
    });
    if (!_isEditing) {
      // Always call onNoteChanged, whether creating or updating
      widget.onNoteChanged(_noteController.text);
    }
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CustomIconWidget(
                    iconName: 'note',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 20,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    "Personal Notes",
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: _toggleEditing,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                  decoration: BoxDecoration(
                    color: _isEditing ? AppTheme.getSuccessColor(true).withValues(alpha: 0.1) : AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomIconWidget(
                        iconName: _isEditing ? 'check' : 'edit',
                        color: _isEditing ? AppTheme.getSuccessColor(true) : AppTheme.lightTheme.colorScheme.primary,
                        size: 14,
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        _isEditing ? "Save" : "Edit",
                        style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                          color: _isEditing ? AppTheme.getSuccessColor(true) : AppTheme.lightTheme.colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          _isEditing ? _buildEditingView() : _buildReadOnlyView(),
        ],
      ),
    );
  }

  Widget _buildEditingView() {
    return TextField(
      controller: _noteController,
      maxLines: 5,
      decoration: InputDecoration(
        hintText: "Add your personal notes about this content...",
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: AppTheme.lightTheme.colorScheme.primary,
            width: 2,
          ),
        ),
        contentPadding: EdgeInsets.all(3.w),
      ),
      style: AppTheme.lightTheme.textTheme.bodyMedium,
      onSubmitted: (_) {
        if (_isEditing) _toggleEditing();
      },
    );
  }

  Widget _buildReadOnlyView() {
    final hasNote = _noteController.text.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: hasNote ? AppTheme.lightTheme.colorScheme.surface : AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: hasNote
          ? Text(
              _noteController.text,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                height: 1.5,
              ),
            )
          : Text(
              "No notes added yet. Tap edit to add your thoughts about this content.",
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
    );
  }
}
