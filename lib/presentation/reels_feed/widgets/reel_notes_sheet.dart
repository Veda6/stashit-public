// lib/presentation/reels_feed/widgets/reel_notes_sheet.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../models/media_content.dart';
import '../../../services/api_service.dart';

/// Half-screen bottom sheet for personal notes — like Instagram comments.
class ReelNotesSheet extends StatefulWidget {
  final MediaContent content;
  final Function(String) onNotesSaved;

  const ReelNotesSheet({
    super.key,
    required this.content,
    required this.onNotesSaved,
  });

  @override
  State<ReelNotesSheet> createState() => _ReelNotesSheetState();
}

class _ReelNotesSheetState extends State<ReelNotesSheet> {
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
        setState(() {
          _hasChanges = false;
          _isSaving = false;
        });
      }
    } catch (e) {
      if (mounted) {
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
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: Container(
        height: 50.h,
        decoration: const BoxDecoration(
          color: Color(0xFF1C1C1E),
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: EdgeInsets.only(top: 1.h),
            width: 10.w,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
            child: Row(
              children: [
                const Text(
                  'Personal Notes',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                if (_hasChanges)
                  GestureDetector(
                    onTap: _isSaving ? null : _saveNotes,
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.blueAccent,
                            ),
                          )
                        : const Text(
                            'Save',
                            style: TextStyle(
                              color: Colors.blueAccent,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
              ],
            ),
          ),

          Divider(color: Colors.white12, height: 1),

          // Character count
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.5.h),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                '${_notesController.text.length}/$_maxLength',
                style: TextStyle(
                  color: _notesController.text.length > _maxLength * 0.9
                      ? Colors.redAccent
                      : Colors.white38,
                  fontSize: 11,
                ),
              ),
            ),
          ),

          // Notes text field
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: TextField(
                controller: _notesController,
                maxLength: _maxLength,
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                style: const TextStyle(color: Colors.black, fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Add personal notes about this content...',
                  hintStyle: TextStyle(
                    color: Colors.white.withValues(alpha: 0.3),
                    fontSize: 14,
                  ),
                  border: InputBorder.none,
                  counterText: '',
                ),
              ),
            ),
          ),

          SizedBox(height: 1.h),
        ],
      ),
    ),
    );
  }
}

