import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';
import '../../../models/user_profile.dart';

class ContentManagementSectionWidget extends StatefulWidget {
  final UserProfile userProfile;

  const ContentManagementSectionWidget({Key? key, required this.userProfile}) : super(key: key);

  @override
  State<ContentManagementSectionWidget> createState() =>
      _ContentManagementSectionWidgetState();
}

class _ContentManagementSectionWidgetState
    extends State<ContentManagementSectionWidget> {
  bool _autoArchiveEnabled = true;
  bool _duplicateDetectionEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Text(
              'Content Management',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          _buildContentItem(
            context,
            'Default Categories',
            'category',
                () => _handleDefaultCategories(context),
          ),
          _buildDivider(),
          _buildToggleItem(
            context,
            'Auto-Archive Old Content',
            'archive',
            _autoArchiveEnabled,
                (value) => setState(() => _autoArchiveEnabled = value),
          ),
          _buildDivider(),
          _buildToggleItem(
            context,
            'Duplicate Detection',
            'content_copy',
            _duplicateDetectionEnabled,
                (value) => setState(() => _duplicateDetectionEnabled = value),
          ),
          _buildDivider(),
          _buildContentItem(
            context,
            'Storage Management',
            'storage',
                () => _handleStorageManagement(context),
          ),
        ],
      ),
    );
  }

  Widget _buildContentItem(
      BuildContext context,
      String title,
      String iconName,
      VoidCallback onTap,
      ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: iconName,
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            CustomIconWidget(
              iconName: 'chevron_right',
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleItem(
      BuildContext context,
      String title,
      String iconName,
      bool value,
      ValueChanged<bool> onChanged,
      ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: Theme.of(context).colorScheme.primary,
            size: 20,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: const Divider(height: 1),
    );
  }

  void _handleDefaultCategories(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Default Categories settings opened')),
    );
  }

  void _handleStorageManagement(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Storage Management'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cache Size: 245 MB'),
            SizedBox(height: 2.h),
            Text('Offline Content: 1.2 GB'),
            SizedBox(height: 2.h),
            Text('Total Storage Used: 1.4 GB'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache cleared successfully')),
              );
            },
            child: const Text('Clear Cache'),
          ),
        ],
      ),
    );
  }
}
