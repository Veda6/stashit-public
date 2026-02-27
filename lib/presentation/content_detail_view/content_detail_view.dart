import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sizer/sizer.dart';
import 'package:saveitai/presentation/content_detail_view/widgets/recipe_metadata_widget.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_export.dart';
import '../../models/media_content.dart';
import '../../services/api_service.dart';
import '../../widgets/snackbar_helper.dart';
import './widgets/action_buttons_widget.dart';
import './widgets/content_info_widget.dart';
import './widgets/enriched_metadata_widget.dart';
import './widgets/hero_section_widget.dart';
import './widgets/notes_section_widget.dart';
import './widgets/related_content_widget.dart';
import './widgets/tags_section_widget.dart';

class ContentDetailView extends StatefulWidget {
  final MediaContent content;

  const ContentDetailView({super.key, required this.content});

  @override
  State<ContentDetailView> createState() => _ContentDetailViewState();
}

class _ContentDetailViewState extends State<ContentDetailView> {
  late Map<String, dynamic> contentData;
  late List<MediaContent> relatedContent;
  bool _showRecategorizeModal = false;
  bool _isDeleting = false; // CHANGE: Track deletion state
  bool _isReprocessing = false;
  late bool _excludeFromSuggestions;

  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    contentData = _convertMediaContentToUiMap(widget.content);
    _excludeFromSuggestions = widget.content.excludeFromSuggestions;
    relatedContent = [];
    _fetchRelatedContent();
  }

  Future<void> _fetchRelatedContent() async {
    try {
      final result = await _apiService.getRelatedContent(widget.content.id, limit: 5);
      setState(() {
        relatedContent = result;
      });
    } catch (e) {
      setState(() {
        relatedContent = [];
      });
      Fluttertoast.showToast(msg: "Failed to load related content");
    }
  }

  Map<String, dynamic> _convertMediaContentToUiMap(MediaContent content) {
    final bool isVideo = content.videoUrl != null && content.videoUrl!.isNotEmpty;
    return {
      "id": content.id,
      "title": content.title ?? 'Untitled',
      "description": content.description ?? '',
      "thumbnail": content.imageUrl ?? '',
      "type": isVideo ? "video" : "image",
      "imageUrl": content.imageUrl ?? '',
      "mapUrl": content.mapUrl ?? '',
      "videoUrl": content.videoUrl ?? '',
      "contentType": content.contentType?.name ?? 'OTHER',
      "categories": content.categories ?? [],
      "tags": content.tags ?? [],
      "userCategories": content.userCategories ?? [],
      "sourceUrl": content.sourceUrl,
      "createdAt": content.createdAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      "metadata": content.metadata ?? <String, dynamic>{},
      "notes": content.personalMessage ?? '',
    };
  }

  void _handleBackPressed() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  Widget _buildProcessWithAiButton() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 1.h),
      child: ElevatedButton.icon(
        onPressed: _showReprocessBottomSheet,
        icon: Icon(Icons.auto_awesome, size: 20),
        label: Text('Process with AI'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.lightTheme.colorScheme.primary,
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(vertical: 1.5.h),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  void _showReprocessBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 12.w, height: 0.5.h,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              Text('Process with AI',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              SizedBox(height: 0.5.h),
              Text('Choose how you want AI to process this content',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  )),
              SizedBox(height: 2.h),
              _buildReprocessOption(
                icon: Icons.bolt,
                title: 'Quick Categorize',
                description: 'Auto-categorize and add tags',
                level: 'QUICK',
              ),
              SizedBox(height: 1.h),
              _buildReprocessOption(
                icon: Icons.auto_awesome,
                title: 'Full Extraction',
                description: 'Deep AI analysis — extract all details',
                level: 'FULL',
              ),
              SizedBox(height: 1.h),
              _buildReprocessOption(
                icon: Icons.summarize,
                title: 'Summarize',
                description: 'Get a concise summary of the content',
                level: 'SUMMARIZE',
              ),
              SizedBox(height: 2.h),
            ],
          ),
        );
      },
    );
  }

  Widget _buildReprocessOption({
    required IconData icon,
    required String title,
    required String description,
    required String level,
  }) {
    return InkWell(
      onTap: () => _triggerReprocess(level),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
        decoration: BoxDecoration(
          border: Border.all(color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.lightTheme.colorScheme.primary, size: 28),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  Text(description, style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  )),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppTheme.lightTheme.colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }

  void _triggerReprocess(String level) {
    Navigator.of(context).pop(); // Close bottom sheet
    setState(() => _isReprocessing = true);

    _apiService.reprocessContent(widget.content.id, level).then((_) {
      if (mounted) {
        setState(() => _isReprocessing = false);
        showSuccessSnackBar(context, 'Processing', 'AI is processing your content. You\'ll be notified when ready.');
      }
    }).catchError((e) {
      if (mounted) {
        setState(() => _isReprocessing = false);
        showErrorSnackBar(context, 'Failed', 'Failed to start processing: ${e.toString()}');
      }
    });
  }

  void _handleSharePressed() {
    Fluttertoast.showToast(
      msg: "Content shared successfully!",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  void _handleMenuPressed() {
    _showOptionsBottomSheet();
  }

  void _showOptionsBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.outline.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 3.h),
            // _buildBottomSheetOption(
            //   icon: 'category',
            //   title: 'Recategorize',
            //   subtitle: 'Change content category',
            //   onTap: () {
            //     Navigator.pop(context);
            //     _showRecategorizeModal = true;
            //     _showRecategorizeBottomSheet();
            //   },
            // ),
            // _buildBottomSheetOption(
            //   icon: 'archive',
            //   title: 'Archive',
            //   subtitle: 'Move to archived items',
            //   onTap: () {
            //     Navigator.pop(context);
            //     _handleArchive();
            //   },
            // ),
            _buildBottomSheetOption(
              icon: 'delete',
              title: 'Delete',
              subtitle: 'Remove from saved content',
              onTap: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
                _handleDelete();
              },
              isDestructive: true,
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _showRecategorizeBottomSheet() {
    final categories = ['Travel', 'Food', 'Events', 'Education', 'Miscellaneous'];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              margin: EdgeInsets.only(bottom: 3.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.outline.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              "Select Category",
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 3.h),
            ...categories.map((category) => _buildCategoryOption(category)),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSheetOption({
    required String icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: Container(
        width: 10.w,
        height: 5.h,
        decoration: BoxDecoration(
          color: isDestructive ? AppTheme.lightTheme.colorScheme.error.withOpacity(0.1) : AppTheme.lightTheme.colorScheme.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: CustomIconWidget(
            iconName: icon,
            color: isDestructive ? AppTheme.lightTheme.colorScheme.error : AppTheme.lightTheme.colorScheme.primary,
            size: 20,
          ),
        ),
      ),
      title: Text(
        title,
        style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
          color: isDestructive ? AppTheme.lightTheme.colorScheme.error : AppTheme.lightTheme.colorScheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
        ),
      ),
      onTap: onTap,
    );
  }

  Widget _buildCategoryOption(String category) {
    final isSelected = category == contentData["category"];

    return ListTile(
      leading: Container(
        width: 10.w,
        height: 5.h,
        decoration: BoxDecoration(
          color: _getCategoryColor(category).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: CustomIconWidget(
            iconName: _getCategoryIcon(category),
            color: _getCategoryColor(category),
            size: 20,
          ),
        ),
      ),
      title: Text(
        category,
        style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
        ),
      ),
      trailing: isSelected
          ? CustomIconWidget(
              iconName: 'check_circle',
              color: AppTheme.getSuccessColor(true),
              size: 20,
            )
          : null,
      onTap: () {
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        }
        _handleRecategorize(category);
      },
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
      default:
        return 'category';
    }
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'travel':
        return const Color(0xFF2196F3);
      case 'food':
        return const Color(0xFFFF9800);
      case 'events':
        return const Color(0xFF9C27B0);
      case 'education':
        return const Color(0xFF4CAF50);
      default:
        return AppTheme.lightTheme.colorScheme.primary;
    }
  }

  void _handleRecategorize(String newCategory) {
    setState(() {
      contentData["category"] = newCategory;
    });
    Fluttertoast.showToast(
      msg: "Content recategorized to $newCategory",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  void _handleArchive() {
    Fluttertoast.showToast(
      msg: "Content archived successfully",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  // CHANGE: Update _handleDelete to call API and show loading
  void _handleDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Content"),
        content: const Text("Are you sure you want to delete this content? This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } // Close dialog
              setState(() {
                _isDeleting = true; // Show loading
              });
              try {
                await _apiService.deleteMediaContent(contentData["id"]); // CHANGE: Call delete API
                setState(() {
                  _isDeleting = false;
                });
                if (mounted) {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  } // Pop detail view
                  Fluttertoast.showToast(
                    msg: "Content deleted successfully",
                    toastLength: Toast.LENGTH_SHORT,
                    gravity: ToastGravity.BOTTOM,
                  );
                }
              } catch (e) {
                setState(() {
                  _isDeleting = false;
                });
                Fluttertoast.showToast(
                  msg: "Failed to delete content",
                  toastLength: Toast.LENGTH_SHORT,
                  gravity: ToastGravity.BOTTOM,
                );
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: AppTheme.lightTheme.colorScheme.error,
            ),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  void _handlePrimaryAction() async {
    final contentType = contentData["contentType"]?.toString().split('.').last.toLowerCase() ?? '';
    switch (contentType) {
      case 'travel':
      case 'events':
        final mapUrl = contentData["mapUrl"] as String?;
        if (mapUrl != null && mapUrl.isNotEmpty) {
          final uri = Uri.parse(mapUrl);
          if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
            Fluttertoast.showToast(msg: "Could not open map URL");
          }
        } else {
          Fluttertoast.showToast(msg: "No map URL available for this content");
        }
        break;
      case 'food':
        final metadata = contentData['metadata'] as Map<String, dynamic>?;
        final phone = metadata?['phone']?.toString();
        if (phone != null && phone.isNotEmpty) {
          final uri = Uri.parse('tel:$phone');
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri);
          } else {
            Fluttertoast.showToast(msg: "Could not initiate call");
          }
        } else {
          Fluttertoast.showToast(msg: "No phone number available for this restaurant");
        }
        break;
      default:
        final sourceUrl = contentData['sourceUrl'] as String?;
        if (sourceUrl != null && sourceUrl.isNotEmpty) {
          final uri = Uri.parse(sourceUrl);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          } else {
            Fluttertoast.showToast(msg: "Could not open link");
          }
        } else {
          Fluttertoast.showToast(msg: "No link available for this content");
        }
    }
  }

  void _handleSecondaryAction() async {
    final contentType = contentData["contentType"]?.toString().split('.').last.toLowerCase() ?? '';
    if (contentType == 'food') {
      final mapUrl = contentData["mapUrl"] as String?;
      if (mapUrl != null && mapUrl.isNotEmpty) {
        final uri = Uri.parse(mapUrl);
        if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
          Fluttertoast.showToast(msg: "Could not open Google Maps");
        }
      } else {
        Fluttertoast.showToast(msg: "No map URL available for this content");
      }
    } else {
      Fluttertoast.showToast(
        msg: "Secondary action performed",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    }
  }

  void _handleTagsChanged(List<String> newTags) async {
    setState(() {
      contentData["tags"] = newTags;
    });
    try {
      await _apiService.updateMediaContent(contentData["id"], {"tags": newTags});
      Fluttertoast.showToast(msg: "Tags updated successfully");
    } catch (e) {
      Fluttertoast.showToast(msg: "Failed to update tags");
    }
  }

  void _handleNoteChanged(String newNote) async {
    setState(() {
      contentData["notes"] = newNote;
    });
    try {
      await _apiService.updateMediaContent(contentData["id"], {"personalMessage": newNote});
      Fluttertoast.showToast(msg: "Personal message updated");
    } catch (e) {
      Fluttertoast.showToast(msg: "Failed to update personal message");
    }
  }

  Future<void> _handleExcludeToggle(bool value) async {
    setState(() {
      _excludeFromSuggestions = value;
    });
    try {
      await _apiService.updateMediaContent(contentData["id"], {"excludeFromSuggestions": value});
      widget.content.excludeFromSuggestions = value;
      Fluttertoast.showToast(
        msg: value ? "Excluded from AI suggestions" : "Included in AI suggestions",
      );
    } catch (e) {
      // Revert on failure
      setState(() {
        _excludeFromSuggestions = !value;
      });
      Fluttertoast.showToast(msg: "Failed to update preference");
    }
  }

  void _handleRelatedContentTap(MediaContent content) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ContentDetailView(content: content),
      ),
    );
    // Fluttertoast.showToast(
    //   msg: "Opening: ${content.title ?? 'Untitled'}",
    //   toastLength: Toast.LENGTH_SHORT,
    //   gravity: ToastGravity.BOTTOM,
    // );
  }

  void _showRemindMeOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              margin: EdgeInsets.only(bottom: 3.h),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.outline.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Text(
              "Remind Me",
              style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 3.h),
            _buildRemindOption(
              icon: 'schedule',
              title: 'In 1 hour',
              onTap: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
                _scheduleReminder("1 hour");
              },
            ),
            _buildRemindOption(
              icon: 'today',
              title: 'Tomorrow',
              onTap: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
                _scheduleReminder("tomorrow");
              },
            ),
            // _buildRemindOption(
            //   icon: 'location_on',
            //   title: 'When I\'m near this location',
            //   onTap: () {
            //     Navigator.pop(context);
            //     _scheduleReminder("location-based");
            //   },
            // ),
            _buildRemindOption(
              icon: 'date_range',
              title: 'Custom date & time',
              onTap: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }
                _showCustomReminderPicker();
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  Widget _buildRemindOption({
    required String icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 10.w,
        height: 5.h,
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: CustomIconWidget(
            iconName: icon,
            color: AppTheme.lightTheme.colorScheme.primary,
            size: 20,
          ),
        ),
      ),
      title: Text(
        title,
        style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }

  void _scheduleReminder(String type) {
    Fluttertoast.showToast(
      msg: "Reminder scheduled for $type",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  void _showCustomReminderPicker() {
    showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    ).then((date) {
      if (date != null) {
        showTimePicker(
          context: context,
          initialTime: TimeOfDay.now(),
        ).then((time) {
          if (time != null) {
            final reminderDateTime = DateTime(
              date.year,
              date.month,
              date.day,
              time.hour,
              time.minute,
            );
            Fluttertoast.showToast(
              msg: "Reminder set for ${reminderDateTime.day}/${reminderDateTime.month} at ${time.format(context)}",
              toastLength: Toast.LENGTH_LONG,
              gravity: ToastGravity.BOTTOM,
            );
          }
        });
      }
    });
  }

  bool _isYouTubeUrl(String url) {
    return url.contains('youtube.com') || url.contains('youtu.be');
  }

  @override
  Widget build(BuildContext context) {
    final String imageUrl = contentData['imageUrl'] ?? '';
    final String? youtubeUrl = (contentData['sourceUrl'] != null && _isYouTubeUrl(contentData['sourceUrl'])) ? contentData['sourceUrl'] : null;

    // Extract recipe metadata if contentType is RECIPE
    final isRecipe = contentData['contentType']?.toString().toUpperCase() == 'RECIPE';
    final metadata = contentData['metadata'] as Map<String, dynamic>? ?? {};
    final ingredients = List<Map<String, dynamic>>.from(metadata['ingredients'] ?? []);
    final instructions = List<Map<String, dynamic>>.from(metadata['instructions'] ?? []);

    return Stack(
      children: [
        Scaffold(
          backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: AppTheme.lightTheme.colorScheme.surface,
            elevation: 4,
            leading: IconButton(
              icon: CustomIconWidget(
                iconName: 'arrow_back',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 24,
              ),
              onPressed: _handleBackPressed,
            ),
            title: Text(
              contentData["title"],
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            actions: [
              IconButton(
                icon: CustomIconWidget(
                  iconName: 'share',
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  size: 24,
                ),
                onPressed: _handleSharePressed,
              ),
              IconButton(
                icon: CustomIconWidget(
                  iconName: 'more_vert',
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  size: 24,
                ),
                onPressed: _handleMenuPressed,
              ),
            ],
          ),
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 2.0.h),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: HeroSectionWidget(
                    imageUrl: imageUrl,
                    youtubeUrl: youtubeUrl,
                    category: contentData['categories'].isNotEmpty ? contentData['categories'].first.toString().toLowerCase() : 'miscellaneous',
                    sourceUrl: widget.content.sourceUrl,
                    processingLevel: widget.content.processingLevel,
                  ),
                ),
                SizedBox(height: 2.h),
                // Process with AI button for NONE-level content
                if (widget.content.isNoneLevel && !_isReprocessing)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: _buildProcessWithAiButton(),
                  ),
                if (_isReprocessing)
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 3.w),
                        Text('Processing with AI...', style: AppTheme.lightTheme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ContentInfoWidget(
                  contentData: contentData,
                ),
                EnrichedMetadataWidget(
                  contentData: contentData,
                  metadata: contentData["metadata"],
                  onMapPressed: () {
                    Fluttertoast.showToast(
                      msg: "Opening Google Maps",
                      toastLength: Toast.LENGTH_SHORT,
                      gravity: ToastGravity.BOTTOM,
                    );
                  },
                  onMenuPressed: () {
                    Fluttertoast.showToast(
                      msg: "Opening menu link",
                      toastLength: Toast.LENGTH_SHORT,
                      gravity: ToastGravity.BOTTOM,
                    );
                  },
                  onTicketPressed: () {
                    Fluttertoast.showToast(
                      msg: "Opening ticket purchase",
                      toastLength: Toast.LENGTH_SHORT,
                      gravity: ToastGravity.BOTTOM,
                    );
                  },
                  onCalendarPressed: () {
                    Fluttertoast.showToast(
                      msg: "Adding to calendar",
                      toastLength: Toast.LENGTH_SHORT,
                      gravity: ToastGravity.BOTTOM,
                    );
                  },
                ),
                if (isRecipe && (ingredients.isNotEmpty || instructions.isNotEmpty)) ...[
                  RecipeMetadataWidget(
                    ingredients: ingredients,
                    instructions: instructions,
                  ),
                ],
                SizedBox(height: 1.h),
                ActionButtonsWidget(
                  contentData: contentData,
                  onPrimaryAction: _handlePrimaryAction,
                  onSecondaryAction: _handleSecondaryAction,
                ),
                SizedBox(height: 2.h),
                TagsSectionWidget(
                  tags: (contentData["tags"] as List).cast<String>(),
                  onTagsChanged: _handleTagsChanged,
                  contentId: contentData["id"],
                ),
                SizedBox(height: 2.h),
                NotesSectionWidget(
                  initialNote: contentData["notes"] as String?,
                  onNoteChanged: _handleNoteChanged,
                ),
                SizedBox(height: 2.h),
                // AI Suggestions Toggle
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _excludeFromSuggestions
                          ? AppTheme.lightTheme.colorScheme.error.withValues(alpha: 0.2)
                          : AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: _excludeFromSuggestions
                              ? AppTheme.lightTheme.colorScheme.error.withValues(alpha: 0.1)
                              : AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          _excludeFromSuggestions ? Icons.visibility_off_outlined : Icons.auto_awesome_outlined,
                          size: 20,
                          color: _excludeFromSuggestions ? AppTheme.lightTheme.colorScheme.error : AppTheme.lightTheme.colorScheme.primary,
                        ),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Exclude from AI suggestions',
                              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              _excludeFromSuggestions ? 'Hidden from planner recommendations' : 'Used in planner recommendations',
                              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: _excludeFromSuggestions,
                        onChanged: _handleExcludeToggle,
                        activeTrackColor: AppTheme.lightTheme.colorScheme.error.withValues(alpha: 0.5),
                        activeThumbColor: AppTheme.lightTheme.colorScheme.error,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 3.h),
                RelatedContentWidget(
                  relatedContent: relatedContent,
                  onContentTap: _handleRelatedContentTap,
                ),
                SizedBox(height: 10.h),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showRemindMeOptions,
            backgroundColor: AppTheme.lightTheme.colorScheme.primary,
            foregroundColor: Colors.white,
            icon: CustomIconWidget(
              iconName: 'notifications',
              color: Colors.white,
              size: 20,
            ),
            label: const Text("Remind Me"),
          ),
        ),
        if (_isDeleting)
          Container(
            color: Colors.black.withOpacity(0.3),
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
      ],
    );
  }
}
