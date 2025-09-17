import 'dart:async'; // Import async for the Timer
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:smartsave/models/media_content.dart';
import 'package:smartsave/services/gemini/gemini_input_handler.dart';

import '../../core/app_export.dart';
import '../../data/mock_data.dart';
import './widgets/content_preview_widget.dart';
import './widgets/notes_input_widget.dart';
import './widgets/processing_indicator_widget.dart';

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
  String? _processingMessage;
  String? _errorMessage;
  List<MediaContent> _processedContent = [];
  bool _showProcessingResultIndicator = false;

  @override
  void initState() {
    super.initState();

    if (widget.initialUrl != null && widget.initialUrl!.isNotEmpty) {
      _urlController.text = widget.initialUrl!;
    } else if (widget.initialFilePath != null && widget.initialFilePath!.isNotEmpty) {
      // If a file path was passed, create the File object for it
      _selectedFile = File(widget.initialFilePath!);
    }
    _initializeAnimations();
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

  void _saveContent() async {
    HapticFeedback.lightImpact();

    if (_urlController.text.isEmpty && _selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a URL or select a file.')),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
      _showProcessingResultIndicator = true; // Show loading spinner
      _processingMessage = "Processing your content...";
      _errorMessage = null;
      _processedContent = [];
    });

    try {
      final result = await _geminiInputHandler.handleAndSendToGemini(
        _urlController.text.isNotEmpty ? _urlController.text : null,
        _selectedFile,
      );

      // Success Path
      setState(() {
        _processingMessage = "You have Stashed it!"; // Updated message
        if (result != null) {
          _processedContent = result;
        }
        _isProcessing = false; // Stop loading spinner, show success state
        _errorMessage = null;
      });

      // Start timer to hide the *indicator only* after 2 seconds
      Timer(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _showProcessingResultIndicator = false; // Hide the indicator
          });
        }
      });
    } catch (e) {
      // Error Path
      setState(() {
        _errorMessage = "Processing failed: ${e.toString()}";
        _isProcessing = false; // Stop loading spinner, show error state
        _showProcessingResultIndicator = true; // Keep indicator visible to show error
      });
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
      backgroundColor: Colors.black.withOpacity(0.5),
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
                                ProcessingIndicatorWidget(
                                  isVisible: _showProcessingResultIndicator, // Controlled by new state
                                  message: _errorMessage ?? _processingMessage,
                                  isLoading: _isProcessing,
                                  isError: _errorMessage != null,
                                  isSuccess: _processedContent.isNotEmpty && !_isProcessing && _errorMessage == null,
                                ),
                                if (_processedContent.isNotEmpty && !_isProcessing && _errorMessage == null)
                                  ..._processedContent.map(
                                    (content) => Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: ContentPreviewWidget(
                                        thumbnailUrl: content.imageUrl,
                                        title: content.title ?? 'No title',
                                        sourceUrl: content.sourceUrl ?? 'No URL',
                                      ),
                                    ),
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
          color: AppTheme.lightTheme.colorScheme.outline.withOpacity(0.3),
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
            color: AppTheme.lightTheme.colorScheme.shadow.withOpacity(0.1),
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
              color: AppTheme.lightTheme.colorScheme.outline.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              // App logo
              Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: CustomIconWidget(
                    iconName: 'bookmark',
                    color: Colors.white,
                    size: 24,
                  ),
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Stash-It',
                      style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _cancel,
                child: Text(
                  'Cancel',
                  style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    // Determine button state
    bool canSave = (_urlController.text.isNotEmpty || _selectedFile != null) && !_isProcessing;
    bool isSuccessState = _processedContent.isNotEmpty && !_isProcessing && _errorMessage == null;

    Widget buttonContent;

    if (isSuccessState) {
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
          disabledBackgroundColor: AppTheme.lightTheme.colorScheme.outline.withOpacity(0.3),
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
              'Processing...',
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
          disabledBackgroundColor: AppTheme.lightTheme.colorScheme.outline.withOpacity(0.3),
          disabledForegroundColor: AppTheme.lightTheme.colorScheme.onSurface.withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'save',
              color: canSave ? Colors.white : AppTheme.lightTheme.colorScheme.onSurface.withOpacity(0.5),
              size: 20,
            ),
            SizedBox(width: 2.w),
            Text(
              'Save Content',
              style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                color: canSave ? Colors.white : AppTheme.lightTheme.colorScheme.onSurface.withOpacity(0.5),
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
            color: AppTheme.lightTheme.colorScheme.shadow.withOpacity(0.1),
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
}
