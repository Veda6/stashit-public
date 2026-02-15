import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../models/user_profile.dart';
import '../../../widgets/snackbar_helper.dart';

class UserHeaderWidget extends StatelessWidget {
  final UserProfile userProfile;
  final String savedItemCount;
  final String categoryCount;
  final VoidCallback? onEditProfile;

  const UserHeaderWidget({
    Key? key,
    required this.userProfile,
    required this.savedItemCount,
    required this.categoryCount,
    this.onEditProfile,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 16.w,
                height: 16.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: Image.network(
                    userProfile.profilePictureUrl,
                    width: 16.w,
                    height: 16.w,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Center(
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userProfile.username,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      userProfile.email,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onEditProfile,
                icon: CustomIconWidget(
                  iconName: 'edit',
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
              ),
            ],
          ),
          // SizedBox(height: 3.h),
          // Row(
          //   children: [
          //     Expanded(
          //       child: _buildStatCard(
          //         context,
          //         'Saved Items',
          //         savedItemCount, // Replace with actual value if available in userProfile
          //         'bookmark',
          //       ),
          //     ),
          //     SizedBox(width: 3.w),
          //     Expanded(
          //       child: _buildStatCard(
          //         context,
          //         'Categories',
          //         categoryCount, // Replace with actual value if available in userProfile
          //         'category',
          //       ),
          //     ),
          //     // SizedBox(width: 3.w),
          //     // Expanded(
          //     //   child: _buildStatCard(
          //     //     context,
          //     //     'Days Active',
          //     //     '-', // Replace with actual value if available in userProfile
          //     //     'calendar_today',
          //      // ),
          //     //),
          //   ],
          // ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    String iconName,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: Theme.of(context).colorScheme.primary,
            size: 20,
          ),
          SizedBox(height: 1.h),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _handleEditProfile(BuildContext context) {
    showInfoSnackBar(context, 'Coming Soon', 'Edit Profile feature coming soon');
  }
}
