import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class DataStorageSectionWidget extends StatelessWidget {
  const DataStorageSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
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
              'Data & Storage',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          _buildDataItem(
            context,
            'Usage Statistics',
            'analytics',
            () => _handleUsageStatistics(context),
          ),
          _buildDivider(),
          _buildDataItem(
            context,
            'Offline Content',
            'offline_pin',
            () => _handleOfflineContent(context),
          ),
          _buildDivider(),
          _buildDataItem(
            context,
            'Sync Preferences',
            'sync',
            () => _handleSyncPreferences(context),
          ),
          _buildDivider(),
          _buildDataItem(
            context,
            'Backup & Restore',
            'backup',
            () => _handleBackupRestore(context),
          ),
        ],
      ),
    );
  }

  Widget _buildDataItem(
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

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: const Divider(height: 1),
    );
  }

  void _handleUsageStatistics(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Usage Statistics'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatRow('Total Items Saved', '1,247'),
            SizedBox(height: 1.h),
            _buildStatRow('Categories Created', '8'),
            SizedBox(height: 1.h),
            _buildStatRow('Days Active', '127'),
            SizedBox(height: 1.h),
            _buildStatRow('Items Shared', '89'),
            SizedBox(height: 1.h),
            _buildStatRow('Search Queries', '234'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  void _handleOfflineContent(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Offline Content'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Downloaded for offline access:'),
            SizedBox(height: 2.h),
            _buildStatRow('Travel Content', '45 items'),
            SizedBox(height: 1.h),
            _buildStatRow('Food Content', '32 items'),
            SizedBox(height: 1.h),
            _buildStatRow('Education Content', '28 items'),
            SizedBox(height: 2.h),
            Text('Total Storage: 1.2 GB'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Managing offline content...')),
              );
            },
            child: const Text('Manage'),
          ),
        ],
      ),
    );
  }

  void _handleSyncPreferences(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sync Preferences'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sync across devices: Enabled'),
            SizedBox(height: 1.h),
            Text('Auto-sync: Every 30 minutes'),
            SizedBox(height: 1.h),
            Text('Last sync: 2 minutes ago'),
            SizedBox(height: 2.h),
            Text('Devices connected: 3'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Syncing now...')),
              );
            },
            child: const Text('Sync Now'),
          ),
        ],
      ),
    );
  }

  void _handleBackupRestore(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Backup & Restore'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Last backup: Yesterday at 3:24 PM'),
            SizedBox(height: 2.h),
            Text('Backup includes:'),
            SizedBox(height: 1.h),
            Text('• All saved content'),
            Text('• Categories and tags'),
            Text('• App preferences'),
            Text('• Notification settings'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          OutlinedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Restoring from backup...')),
              );
            },
            child: const Text('Restore'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Creating backup...')),
              );
            },
            child: const Text('Backup Now'),
          ),
        ],
      ),
    );
  }
}
