import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class AccountSectionWidget extends StatelessWidget {
  const AccountSectionWidget({super.key});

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
              'Account',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          _buildAccountItem(
            context,
            'Edit Profile',
            'person',
            () => _handleEditProfile(context),
          ),
          _buildDivider(),
          _buildAccountItem(
            context,
            'Email Preferences',
            'email',
            () => _handleEmailPreferences(context),
          ),
          _buildDivider(),
          _buildAccountItem(
            context,
            'Export Data',
            'download',
            () => _handleExportData(context),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountItem(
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

  void _handleEditProfile(BuildContext context) {
    // Navigate to profile editing
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edit Profile feature coming soon')),
    );
  }

  void _handleEmailPreferences(BuildContext context) {
    // Navigate to email preferences
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Email Preferences feature coming soon')),
    );
  }

  void _handleExportData(BuildContext context) {
    // Handle data export
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data export initiated')),
    );
  }
}
