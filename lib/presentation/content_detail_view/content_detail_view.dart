import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/action_buttons_widget.dart';
import './widgets/content_header_widget.dart';
import './widgets/content_info_widget.dart';
import './widgets/enriched_metadata_widget.dart';
import './widgets/hero_section_widget.dart';
import './widgets/notes_section_widget.dart';
import './widgets/related_content_widget.dart';
import './widgets/tags_section_widget.dart';

class ContentDetailView extends StatefulWidget {
  const ContentDetailView({super.key});

  @override
  State<ContentDetailView> createState() => _ContentDetailViewState();
}

class _ContentDetailViewState extends State<ContentDetailView> {
  late Map<String, dynamic> contentData;
  late List<Map<String, dynamic>> relatedContent;
  bool _showRecategorizeModal = false;

  @override
  void initState() {
    super.initState();
    _initializeMockData();
  }

  void _initializeMockData() {
    contentData = {
      "id": 1,
      "title": "Hidden Gems of Santorini: Secret Beaches and Local Tavernas",
      "description":
          "Discover the untouched beauty of Santorini beyond the crowded tourist spots. From secluded beaches to authentic Greek tavernas, explore the island like a local.",
      "category": "Travel",
      "type": "image",
      "thumbnail":
          "https://images.pexels.com/photos/1285625/pexels-photo-1285625.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
      "saveDate": DateTime.now().subtract(const Duration(days: 3)),
      "tags": ["Greece", "Travel", "Beach", "Hidden Gems"],
      "notes":
          "Perfect for our summer vacation! Remember to check the weather before visiting the beaches.",
      "metadata": {
        "address": "Santorini, Cyclades, Greece",
        "weather": "Sunny, 28°C",
        "crowdLevel": "Low to Moderate",
        "rating": 4.8,
        "coordinates": {"lat": 36.3932, "lng": 25.4615}
      }
    };

    relatedContent = [
      {
        "id": 2,
        "title": "Best Greek Islands for First-Time Visitors",
        "category": "Travel",
        "thumbnail":
            "https://images.pexels.com/photos/1010657/pexels-photo-1010657.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
        "saveDate": DateTime.now().subtract(const Duration(days: 7)),
      },
      {
        "id": 3,
        "title": "Traditional Greek Cuisine: Must-Try Dishes",
        "category": "Food",
        "thumbnail":
            "https://images.pexels.com/photos/1640777/pexels-photo-1640777.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
        "saveDate": DateTime.now().subtract(const Duration(days: 5)),
      },
      {
        "id": 4,
        "title": "Mediterranean Photography Workshop",
        "category": "Events",
        "thumbnail":
            "https://images.pexels.com/photos/1264210/pexels-photo-1264210.jpeg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
        "saveDate": DateTime.now().subtract(const Duration(days: 2)),
      },
    ];
  }

  void _handleBackPressed() {
    Navigator.pop(context);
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
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 3.h),
            _buildBottomSheetOption(
              icon: 'category',
              title: 'Recategorize',
              subtitle: 'Change content category',
              onTap: () {
                Navigator.pop(context);
                _showRecategorizeModal = true;
                _showRecategorizeBottomSheet();
              },
            ),
            _buildBottomSheetOption(
              icon: 'archive',
              title: 'Archive',
              subtitle: 'Move to archived items',
              onTap: () {
                Navigator.pop(context);
                _handleArchive();
              },
            ),
            _buildBottomSheetOption(
              icon: 'delete',
              title: 'Delete',
              subtitle: 'Remove from saved content',
              onTap: () {
                Navigator.pop(context);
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
    final categories = [
      'Travel',
      'Food',
      'Events',
      'Education',
      'Miscellaneous'
    ];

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
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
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
          color: isDestructive
              ? AppTheme.lightTheme.colorScheme.error.withValues(alpha: 0.1)
              : AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: CustomIconWidget(
            iconName: icon,
            color: isDestructive
                ? AppTheme.lightTheme.colorScheme.error
                : AppTheme.lightTheme.colorScheme.primary,
            size: 20,
          ),
        ),
      ),
      title: Text(
        title,
        style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
          color: isDestructive
              ? AppTheme.lightTheme.colorScheme.error
              : AppTheme.lightTheme.colorScheme.onSurface,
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
          color: _getCategoryColor(category).withValues(alpha: 0.1),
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
        Navigator.pop(context);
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

  void _handleDelete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Content"),
        content: const Text(
            "Are you sure you want to delete this content? This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
              Fluttertoast.showToast(
                msg: "Content deleted successfully",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
              );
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

  void _handlePrimaryAction() {
    final category = contentData["category"] as String;
    switch (category.toLowerCase()) {
      case 'travel':
        Fluttertoast.showToast(
          msg: "Opening directions to ${contentData["metadata"]["address"]}",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        break;
      case 'food':
        Fluttertoast.showToast(
          msg: "Opening reservation system",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        break;
      case 'events':
        Fluttertoast.showToast(
          msg: "Redirecting to ticket purchase",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
        break;
      default:
        Fluttertoast.showToast(
          msg: "Opening content link",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
        );
    }
  }

  void _handleSecondaryAction() {
    Fluttertoast.showToast(
      msg: "Secondary action performed",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  void _handleTagsChanged(List<String> newTags) {
    setState(() {
      contentData["tags"] = newTags;
    });
  }

  void _handleNoteChanged(String newNote) {
    setState(() {
      contentData["notes"] = newNote;
    });
  }

  void _handleRelatedContentTap(Map<String, dynamic> content) {
    Fluttertoast.showToast(
      msg: "Opening: ${content["title"]}",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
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
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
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
                Navigator.pop(context);
                _scheduleReminder("1 hour");
              },
            ),
            _buildRemindOption(
              icon: 'today',
              title: 'Tomorrow',
              onTap: () {
                Navigator.pop(context);
                _scheduleReminder("tomorrow");
              },
            ),
            _buildRemindOption(
              icon: 'location_on',
              title: 'When I\'m near this location',
              onTap: () {
                Navigator.pop(context);
                _scheduleReminder("location-based");
              },
            ),
            _buildRemindOption(
              icon: 'date_range',
              title: 'Custom date & time',
              onTap: () {
                Navigator.pop(context);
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
          color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1),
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
              msg:
                  "Reminder set for ${reminderDateTime.day}/${reminderDateTime.month} at ${time.format(context)}",
              toastLength: Toast.LENGTH_LONG,
              gravity: ToastGravity.BOTTOM,
            );
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
              child: HeroSectionWidget(contentData: contentData),
            ),
            SizedBox(height: 2.h),
            ContentInfoWidget(contentData: contentData),
            SizedBox(height: 2.h),
            EnrichedMetadataWidget(
              contentData: contentData,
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
            SizedBox(height: 2.h),
            ActionButtonsWidget(
              contentData: contentData,
              onPrimaryAction: _handlePrimaryAction,
              onSecondaryAction: _handleSecondaryAction,
            ),
            SizedBox(height: 2.h),
            TagsSectionWidget(
              tags: (contentData["tags"] as List).cast<String>(),
              onTagsChanged: _handleTagsChanged,
            ),
            SizedBox(height: 2.h),
            NotesSectionWidget(
              initialNote: contentData["notes"] as String?,
              onNoteChanged: _handleNoteChanged,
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
    );
  }
}
