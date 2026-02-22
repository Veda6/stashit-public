// lib/presentation/reels_feed/widgets/reel_notes_page.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../models/media_content.dart';
import '../../../services/api_service.dart';
import '../../../widgets/snackbar_helper.dart';

/// Full-screen notes page for a reel — accessed via the notes button (like comments on Shorts).
class ReelNotesPage extends StatefulWidget {
  final MediaContent content;
  final Function(String) onNotesSaved;

  const ReelNotesPage({
    super.key,
    required this.content,
    required this.onNotesSaved,
  });

  @override
  State<ReelNotesPage> createState() => _ReelNotesPageState();
}

class _ReelNotesPageState extends State<ReelNotesPage> {
  late TextEditingController _notesController;
  final ApiService _apiService = ApiService();
  bool _isSaving = false;
  bool _hasChanges = false;
  final int _maxLength = 500;

  @override
  void initState() {
    super.initState();
    _notesController = TextEditingController(text: widget.content.personalMessage ?? '');
    _notesController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final hasChanges = _notesController.text.trim() != (widget.content.personalMessage ?? '').trim();
    if (hasChanges != _hasChanges) {
      setState(() => _hasChanges = hasChanges);
    }
  }

  Future<void> _saveNotes() async {
    if (!_hasChanges) return;
    HapticFeedback.lightImpact();

    setState(() => _isSaving = true);
    try {
      final message = _notesController.text.trim();
      await _apiService.updateMediaContent(widget.content.id, {
        'personalMessage': message.isEmpty ? null : message,
      });
      widget.onNotesSaved(message);
      if (mounted) {
        showSuccessSnackBar(context, 'Saved', 'Personal notes updated');
        setState(() {
          _hasChanges = false;
          _isSaving = false;
        });
      }
    } catch (e) {
      if (mounted) {
        showErrorSnackBar(context, 'Error', 'Failed to save notes: $e');
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  void dispose() {
    _notesController.removeListener(_onTextChanged);
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Personal Notes',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (_hasChanges)
            TextButton(
              onPressed: _isSaving ? null : _saveNotes,
              child: _isSaving
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppTheme.lightTheme.colorScheme.primary,
                      ),
                    )
                  : Text(
                      'Save',
                      style: TextStyle(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
            ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Content title
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  if (widget.content.imageUrl != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CustomImageWidget(
                        imageUrl: widget.content.imageUrl!,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),
                    ),
                  if (widget.content.imageUrl != null) SizedBox(width: 3.w),
                  Expanded(
                    child: Text(
                      widget.content.title ?? 'Untitled',
                      style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 3.h),

            // Notes label
            Row(
              children: [
                CustomIconWidget(
                  iconName: 'edit_note',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 22,
                ),
                SizedBox(width: 2.w),
                Text(
                  'Your Notes',
                  style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '${_notesController.text.length}/$_maxLength',
                  style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                    color: _notesController.text.length > _maxLength * 0.9
                        ? AppTheme.getWarningColor(true)
                        : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.5.h),

            // Notes text field
            Expanded(
              child: TextField(
                controller: _notesController,
                maxLength: _maxLength,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: InputDecoration(
                  hintText: 'Add personal notes, reminders, or thoughts about this content...',
                  hintStyle: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant
                        .withValues(alpha: 0.6),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      width: 2,
                    ),
                  ),
                  filled: true,
                  fillColor: AppTheme.lightTheme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.2),
                  contentPadding: EdgeInsets.all(4.w),
                  counterText: '',
                ),
                style: AppTheme.lightTheme.textTheme.bodyMedium,
              ),
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }
}

