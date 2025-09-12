import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../../data/profile_mock_data.dart';
import '../../../models/user_profile.dart';
import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

class AboutSectionWidget extends StatelessWidget {
  final UserProfile userProfile;

  const AboutSectionWidget({Key? key, required this.userProfile}) : super(key: key);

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
              'About',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ListTile(
            leading: CircleAvatar(
              backgroundImage: userProfile.profilePictureUrl.isNotEmpty
                  ? NetworkImage(userProfile.profilePictureUrl)
                  : const AssetImage('assets/images/default_avatar.png') as ImageProvider,
            ),
            title: Text(userProfile.username),
            subtitle: Text(userProfile.email),
            trailing: Text(userProfile.phone),
          ),
          _buildDivider(),
          _buildAboutItem(
            context,
            'App Version',
            'info',
            mockAppInfo["App Version"],
            null,
          ),
          _buildDivider(),
          _buildAboutItem(
            context,
            'Privacy Policy',
            'privacy_tip',
            null,
                () => _handlePrivacyPolicy(context),
          ),
          _buildDivider(),
          _buildAboutItem(
            context,
            'Terms of Service',
            'description',
            null,
                () => _handleTermsOfService(context),
          ),
          _buildDivider(),
          _buildAboutItem(
            context,
            'Send Feedback',
            'feedback',
            null,
                () => _handleSendFeedback(context),
          ),
          _buildDivider(),
          _buildAboutItem(
            context,
            'Rate App',
            'star',
            null,
                () => _handleRateApp(context),
          ),
          _buildDivider(),
          _buildAboutItem(
            context,
            'Help & Support',
            'help',
            null,
                () => _handleHelpSupport(context),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutItem(
      BuildContext context,
      String title,
      String iconName,
      String? subtitle,
      VoidCallback? onTap,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 0.5.h),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (onTap != null)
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

  void _handlePrivacyPolicy(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening Privacy Policy...')),
    );
  }

  void _handleTermsOfService(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening Terms of Service...')),
    );
  }

  void _handleSendFeedback(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Feedback'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Tell us what you think about SmartSave...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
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
                const SnackBar(content: Text('Thank you for your feedback!')),
              );
            },
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }

  void _handleRateApp(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rate SmartSave'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Enjoying SmartSave? Please rate us on the App Store!'),
            SizedBox(height: 2.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                    (index) => Padding(
                  padding: EdgeInsets.symmetric(horizontal: 0.5.w),
                  child: CustomIconWidget(
                    iconName: 'star',
                    color: Colors.amber,
                    size: 24,
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Opening App Store...')),
              );
            },
            child: const Text('Rate Now'),
          ),
        ],
      ),
    );
  }

  void _handleHelpSupport(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & Support'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Need help? Choose an option:'),
            SizedBox(height: 2.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'email',
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              title: Text('Email Support'),
              subtitle: Text('support@smartsave.app'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Opening email app...')),
                );
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'help',
                color: Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              title: Text('FAQ'),
              subtitle: Text('Common questions'),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Opening FAQ...')),
                );
              },
            ),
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
}
