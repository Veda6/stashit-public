import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';
import '../../../models/user_profile.dart';
import '../../../services/api_service.dart';
import './edit_profile_page.dart';

class AccountSectionWidget extends StatelessWidget {
  final UserProfile userProfile;
  final ValueChanged<UserProfile> onProfileUpdated;

  const AccountSectionWidget({
    Key? key,
    required this.userProfile,
    required this.onProfileUpdated,
  }) : super(key: key);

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



  void _handleEditProfile(BuildContext context) async {
    // Fetch latest profile before editing
    final apiService = ApiService();
    final userJson = await apiService.getCurrentUser();
    final latestProfile = UserProfile.fromJson(userJson);

    final updatedProfile = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => EditProfilePage(userProfile: latestProfile),
      ),
    );
    if (updatedProfile != null && context.mounted) {
      onProfileUpdated(updatedProfile);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully')),
      );
    }
  }
}