import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/category_prediction_widget.dart';
import './widgets/content_preview_widget.dart';
import './widgets/location_toggle_widget.dart';
import './widgets/notes_input_widget.dart';
import './widgets/processing_indicator_widget.dart';
import './widgets/quick_tags_widget.dart';

class ShareExtensionInterface extends StatefulWidget {
  const ShareExtensionInterface({super.key});

  @override
  State<ShareExtensionInterface> createState() =>
      _ShareExtensionInterfaceState();
}

class _ShareExtensionInterfaceState extends State<ShareExtensionInterface>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late AnimationController _fadeController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  final TextEditingController _notesController = TextEditingController();

  // Mock shared content data
  final Map<String, dynamic> _sharedContent = {
    "url": "https://www.timeout.com/tokyo/restaurants/best-ramen-shops-tokyo",
    "title": "The 15 best ramen shops in Tokyo you need to try",
    "thumbnail":
        "https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=400&h=300&fit=crop",
    "source": "timeout.com",
    "type": "article",
    "description":
        "From traditional tonkotsu to innovative fusion bowls, discover Tokyo's finest ramen destinations.",
  };

  // Processing state
  bool _isProcessing = true;
  bool _locationEnabled = false;
  bool _isLocationLoading = false;
  String? _currentLocation;
  String _selectedCategory = "Food";
  List<String> _selectedTags = [];

  // Available options
  final List<String> _availableCategories = [
    "Food",
    "Travel",
    "Events",
    "Education",
    "Miscellaneous"
  ];

  final List<String> _recentTags = [
    "must-try",
    "tokyo",
    "foodie",
    "weekend-plans"
  ];

  final List<String> _suggestedTags = [
    "ramen",
    "japanese-cuisine",
    "restaurant-guide",
    "local-favorites"
  ];

  // Processing steps
  List<ProcessingStep> _processingSteps = [];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startProcessing();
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

  void _startProcessing() {
    setState(() {
      _processingSteps = [
        ProcessingStep(
          description: "Extracting metadata...",
          status: ProcessingStatus.inProgress,
        ),
        ProcessingStep(
          description: "Generating thumbnail...",
          status: ProcessingStatus.pending,
        ),
        ProcessingStep(
          description: "Analyzing content category...",
          status: ProcessingStatus.pending,
        ),
        ProcessingStep(
          description: "Fetching location data...",
          status: ProcessingStatus.pending,
        ),
      ];
    });

    // Simulate processing steps
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _processingSteps = [
            ProcessingStep(
              description: "Extracting metadata...",
              status: ProcessingStatus.completed,
            ),
            ProcessingStep(
              description: "Generating thumbnail...",
              status: ProcessingStatus.inProgress,
            ),
            ProcessingStep(
              description: "Analyzing content category...",
              status: ProcessingStatus.pending,
            ),
            ProcessingStep(
              description: "Fetching location data...",
              status: ProcessingStatus.pending,
            ),
          ];
        });
      }
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _processingSteps = [
            ProcessingStep(
              description: "Extracting metadata...",
              status: ProcessingStatus.completed,
            ),
            ProcessingStep(
              description: "Generating thumbnail...",
              status: ProcessingStatus.completed,
            ),
            ProcessingStep(
              description: "Analyzing content category...",
              status: ProcessingStatus.inProgress,
            ),
            ProcessingStep(
              description: "Fetching location data...",
              status: ProcessingStatus.pending,
            ),
          ];
        });
      }
    });

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _processingSteps = [
            ProcessingStep(
              description: "Extracting metadata...",
              status: ProcessingStatus.completed,
            ),
            ProcessingStep(
              description: "Generating thumbnail...",
              status: ProcessingStatus.completed,
            ),
            ProcessingStep(
              description: "Analyzing content category...",
              status: ProcessingStatus.completed,
            ),
            ProcessingStep(
              description: "Fetching location data...",
              status: ProcessingStatus.inProgress,
            ),
          ];
        });
      }
    });

    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _processingSteps = [
            ProcessingStep(
              description: "Extracting metadata...",
              status: ProcessingStatus.completed,
            ),
            ProcessingStep(
              description: "Generating thumbnail...",
              status: ProcessingStatus.completed,
            ),
            ProcessingStep(
              description: "Analyzing content category...",
              status: ProcessingStatus.completed,
            ),
            ProcessingStep(
              description: "Fetching location data...",
              status: ProcessingStatus.completed,
            ),
          ];
          _isProcessing = false;
        });
      }
    });
  }

  void _toggleLocation(bool enabled) {
    setState(() {
      _locationEnabled = enabled;
      if (enabled) {
        _isLocationLoading = true;
        _currentLocation = null;
      } else {
        _currentLocation = null;
        _isLocationLoading = false;
      }
    });

    if (enabled) {
      // Simulate location fetching
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted && _locationEnabled) {
          setState(() {
            _isLocationLoading = false;
            _currentLocation = "Shibuya, Tokyo, Japan";
          });
        }
      });
    }
  }

  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
    });
  }

  void _saveContent() {
    HapticFeedback.lightImpact();

    // Show success feedback
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'check_circle',
              color: AppTheme.getSuccessColor(true),
              size: 20,
            ),
            SizedBox(width: 2.w),
            const Text('Content saved successfully!'),
          ],
        ),
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 2),
      ),
    );

    // Close extension after brief delay
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        Navigator.of(context).pop();
      }
    });
  }

  void _saveAndOpenApp() {
    HapticFeedback.lightImpact();
    Navigator.pushNamed(context, AppRoutes.homeFeed);
  }

  void _cancel() {
    HapticFeedback.lightImpact();
    _slideController.reverse().then((_) {
      Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _slideController.dispose();
    _fadeController.dispose();
    _notesController.dispose();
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
                                ContentPreviewWidget(
                                  thumbnailUrl:
                                      _sharedContent["thumbnail"] as String?,
                                  title: _sharedContent["title"] as String,
                                  sourceUrl: _sharedContent["url"] as String,
                                  isLoading: _isProcessing,
                                ),
                                SizedBox(height: 2.h),
                                ProcessingIndicatorWidget(
                                  steps: _processingSteps,
                                  isVisible: _isProcessing,
                                ),
                                if (_isProcessing) SizedBox(height: 2.h),
                                CategoryPredictionWidget(
                                  predictedCategory: "Food",
                                  confidence: 0.92,
                                  availableCategories: _availableCategories,
                                  selectedCategory: _selectedCategory,
                                  onCategorySelected: (category) {
                                    setState(() {
                                      _selectedCategory = category;
                                    });
                                  },
                                ),
                                SizedBox(height: 2.h),
                                QuickTagsWidget(
                                  recentTags: _recentTags,
                                  suggestedTags: _suggestedTags,
                                  selectedTags: _selectedTags,
                                  onTagToggle: _toggleTag,
                                ),
                                SizedBox(height: 2.h),
                                NotesInputWidget(
                                  controller: _notesController,
                                  onChanged: (value) {
                                    setState(() {});
                                  },
                                ),
                                SizedBox(height: 2.h),
                                LocationToggleWidget(
                                  isEnabled: _locationEnabled,
                                  currentLocation: _currentLocation,
                                  isLoading: _isLocationLoading,
                                  onToggle: _toggleLocation,
                                ),
                                SizedBox(height: 3.h),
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
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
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
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.3),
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
                      'SmartSave',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 2.w, vertical: 0.5.h),
                          decoration: BoxDecoration(
                            color: AppTheme.getSuccessColor(true)
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomIconWidget(
                                iconName: 'auto_awesome',
                                color: AppTheme.getSuccessColor(true),
                                size: 12,
                              ),
                              SizedBox(width: 1.w),
                              Text(
                                'Auto-categorized',
                                style: AppTheme.lightTheme.textTheme.labelSmall
                                    ?.copyWith(
                                  color: AppTheme.getSuccessColor(true),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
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
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color:
                AppTheme.lightTheme.colorScheme.shadow.withValues(alpha: 0.1),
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
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _saveContent,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: AppTheme
                      .lightTheme.colorScheme.outline
                      .withValues(alpha: 0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isProcessing
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 5.w,
                            height: 5.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Text(
                            'Processing...',
                            style: AppTheme.lightTheme.textTheme.labelLarge
                                ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomIconWidget(
                            iconName: 'save',
                            color: Colors.white,
                            size: 20,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'Save Content',
                            style: AppTheme.lightTheme.textTheme.labelLarge
                                ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            SizedBox(height: 1.h),
            SizedBox(
              width: double.infinity,
              height: 6.h,
              child: OutlinedButton(
                onPressed: _isProcessing ? null : _saveAndOpenApp,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.lightTheme.colorScheme.primary,
                  side: BorderSide(
                    color: AppTheme.lightTheme.colorScheme.primary,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomIconWidget(
                      iconName: 'open_in_new',
                      color: AppTheme.lightTheme.colorScheme.primary,
                      size: 20,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'Save & Open App',
                      style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}