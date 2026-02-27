import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:saveitai/services/gemini/gemini_input_handler.dart';

import '../../core/app_export.dart';
import '../../widgets/snackbar_helper.dart';
import './widgets/notes_input_widget.dart';
import './widgets/processing_tier_widget.dart';
import './widgets/user_categories_widget.dart';

class ShareExtensionInterface extends StatefulWidget {
  final String? initialUrl;
  final String? initialFilePath;

  const ShareExtensionInterface({super.key, this.initialUrl, this.initialFilePath});

  @override
  State<ShareExtensionInterface> createState() => _ShareExtensionInterfaceState();
}

class _ShareExtensionInterfaceState extends State<ShareExtensionInterface> with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _urlController = TextEditingController();
  File? _selectedFile;

  final GeminiInputHandler _geminiInputHandler = GeminiInputHandler();

  // Processing state
  bool _isProcessing = false;
  bool _isSuccess = false;

  // Processing tier and user categories
  ProcessingTier _selectedTier = ProcessingTier.full;
  ProcessingTier? _autoDetectedTier;
  bool _showSummarize = false;
  List<String> _userCategories = [];

  @override
  void initState() {
    super.initState();

    if (widget.initialUrl != null && widget.initialUrl!.isNotEmpty) {
      _urlController.text = widget.initialUrl!;
      _autoDetectTier(widget.initialUrl);
    } else if (widget.initialFilePath != null && widget.initialFilePath!.isNotEmpty) {
      _selectedFile = File(widget.initialFilePath!);
      _showSummarize = true;
      _autoDetectedTier = ProcessingTier.full;
      _selectedTier = ProcessingTier.full;
    }
    _initializeAnimations();
  }

  void _autoDetectTier(String? url) {
    final detected = ProcessingTierWidget.detectTierForUrl(url);
    setState(() {
      _autoDetectedTier = detected;
      _selectedTier = detected;
      _showSummarize = ProcessingTierWidget.shouldShowSummarize(url, _selectedFile != null);
    });
  }

  void _initializeAnimations() {
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    ));

    _slideController.forward();
    _fadeController.forward();
  }

  Future<void> _pickFile() async {
    // Use FilePicker to pick any file type
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.any, // Allows picking any file type
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedFile = File(result.files.single.path!);
        _urlController.clear(); // Clear the URL field as we are using a file
      });
    } else {
      // User canceled the picker
    }
  }

  // CHANGE: This method is now much simpler. It just sends the request and shows a success message.
  void _saveContent() async {
    HapticFeedback.lightImpact();

    if (_urlController.text.isEmpty && _selectedFile == null) {
      showInfoSnackBar(context, 'Missing input', 'Please enter a URL or select a file.');
      return;
    }

    setState(() {
      _isProcessing = true;
      _isSuccess = false;
    });

    try {
      // Get the personal message from notes controller (trim and pass null if empty)
      final personalMessage = _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null;

      await _geminiInputHandler.handleAndSendToGemini(
        _urlController.text.isNotEmpty ? _urlController.text : null,
        _selectedFile,
        personalMessage: personalMessage,
        processingLevel: ProcessingTierWidget.tierToApiString(_selectedTier),
        userCategories: _userCategories.isNotEmpty ? _userCategories : null,
      );

      // Success Path
      setState(() {
        _isProcessing = false;
        _isSuccess = true;
      });
    } catch (e) {
      // Error Path
      setState(() {
        _isProcessing = false;
      });
      // Show error toast for the failed save
      showErrorSnackBar(context, 'Failed', 'Failed to save: ${e.toString()}');
    }
  }

  void _cancel() {
    HapticFeedback.lightImpact();
    _slideController.reverse().then((_) {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    _notesController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: 0.5),
      body: GestureDetector(
        onTap: _cancel,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          child: SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: GestureDetector(
                  onTap: () {}, // Prevent dismissal when tapping content
                  child: Container(
                    width: double.infinity,
                    constraints: BoxConstraints(
                      maxHeight: 85.h,
                      minHeight: 60.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.scaffoldBackgroundColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildHeader(),
                        Flexible(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(horizontal: 4.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 2.h),
                                _buildInputSection(),
                                SizedBox(height: 2.h),
                                ProcessingTierWidget(
                                  selectedTier: _selectedTier,
                                  autoDetectedTier: _autoDetectedTier,
                                  showSummarize: _showSummarize,
                                  onTierChanged: (tier) {
                                    setState(() {
                                      _selectedTier = tier;
                                    });
                                  },
                                ),
                                SizedBox(height: 2.h),
                                UserCategoriesWidget(
                                  selectedCategories: _userCategories,
                                  sourceUrl: _urlController.text,
                                  onCategoriesChanged: (categories) {
                                    setState(() {
                                      _userCategories = categories;
                                    });
                                  },
                                ),
                                SizedBox(height: 2.h),
                                NotesInputWidget(
                                  controller: _notesController,
                                  onChanged: (value) {
                                    setState(() {});
                                  },
                                ),
                                SizedBox(height: 2.h),
                              ],
                            ),
                          ),
                        ),
                        _buildActionButtons(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputSection() {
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
        children: [
          TextField(
            controller: _urlController,
            decoration: InputDecoration(
              hintText: 'Enter a URL',
              prefixIcon: Icon(Icons.link),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
            onChanged: (value) {
              // This setState must run on EVERY change (including deletion)
              // to force the action button to rebuild and re-check its state.
              setState(() {
                if (value.isNotEmpty) {
                  _selectedFile = null;
                }
              });
            },
          ),
          SizedBox(height: 1.h),
          Text(
            'OR',
            style: AppTheme.lightTheme.textTheme.bodySmall,
          ),
          SizedBox(height: 1.h),
          OutlinedButton.icon(
            onPressed: _pickFile,
            icon: CustomIconWidget(iconName: 'attach_file', size: 20, color: AppTheme.lightTheme.colorScheme.primary),
            label: Text(
              _selectedFile == null ? 'Attach a file' : 'File: ${_selectedFile!.path.split('/').last}',
              overflow: TextOverflow.ellipsis,
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: Size(double.infinity, 5.h),
              side: BorderSide(color: AppTheme.lightTheme.colorScheme.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 12.w,
            height: 0.5.h,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 1.5.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: _cancel,
                child: Container(
                  width: 9.w,
                  height: 9.w,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Icon(
                      Icons.close,
                      size: 20,
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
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

  // CHANGE: The action buttons now handle the new success state.
  Widget _buildActionButtons() {
    bool canSave = (_urlController.text.isNotEmpty || _selectedFile != null) && !_isProcessing && !_isSuccess;

    Widget buttonContent;

    if (_isSuccess) {
      // After success, show a "Done" button
      buttonContent = ElevatedButton.icon(
        icon: CustomIconWidget(iconName: 'check', color: Colors.white, size: 20),
        label: Text('Done',
            style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            )),
        onPressed: _cancel, // The "Done" button just closes the modal
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.getSuccessColor(true), // Green success color
          foregroundColor: Colors.white,
          minimumSize: Size(double.infinity, 6.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } else if (_isProcessing) {
      // While processing, show the disabled loading button
      buttonContent = ElevatedButton(
        onPressed: null, // Disabled
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.lightTheme.colorScheme.primary,
          disabledBackgroundColor: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 5.w,
              height: 5.w,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            SizedBox(width: 3.w),
            Text(
              'Saving...',
              style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    } else {
      // Default state: Show the "Save Content" button (enabled or disabled)
      buttonContent = ElevatedButton(
        onPressed: canSave ? _saveContent : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.lightTheme.colorScheme.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
          disabledForegroundColor: AppTheme.lightTheme.colorScheme.onSurface.withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'save',
              color: canSave ? Colors.white : AppTheme.lightTheme.colorScheme.onSurface.withValues(alpha: 0.5),
              size: 20,
            ),
            SizedBox(width: 2.w),
            Text(
              _getButtonLabel(),
              style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                color: canSave ? Colors.white : AppTheme.lightTheme.colorScheme.onSurface.withValues(alpha: 0.5),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    // Return the main container housing the button
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              height: 6.h,
              child: buttonContent, // Render the button determined above
            ),
          ],
        ),
      ),
    );
  }

  String _getButtonLabel() {
    switch (_selectedTier) {
      case ProcessingTier.none:
        return 'Save';
      case ProcessingTier.quick:
        return 'Save & Categorize';
      case ProcessingTier.full:
        return 'Save & Extract';
      case ProcessingTier.summarize:
        return 'Save & Summarize';
    }
  }
}
