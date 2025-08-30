import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class AdvancedOptionsSection extends StatefulWidget {
  final bool groupNotifications;
  final String selectedSound;
  final bool vibrationEnabled;
  final Function(bool) onGroupingToggle;
  final Function(String) onSoundChange;
  final Function(bool) onVibrationToggle;
  final Function() onResetToDefaults;

  const AdvancedOptionsSection({
    super.key,
    required this.groupNotifications,
    required this.selectedSound,
    required this.vibrationEnabled,
    required this.onGroupingToggle,
    required this.onSoundChange,
    required this.onVibrationToggle,
    required this.onResetToDefaults,
  });

  @override
  State<AdvancedOptionsSection> createState() => _AdvancedOptionsSectionState();
}

class _AdvancedOptionsSectionState extends State<AdvancedOptionsSection> {
  final List<String> _soundOptions = [
    'Default',
    'Gentle Chime',
    'Soft Bell',
    'Nature Sound',
    'Silent',
  ];

  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.getBorderColor(
              Theme.of(context).brightness == Brightness.light),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Row(
              children: [
                CustomIconWidget(
                  iconName: 'settings',
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                SizedBox(width: 3.w),
                Expanded(
                  child: Text(
                    'Advanced Options',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                CustomIconWidget(
                  iconName: _isExpanded ? 'expand_less' : 'expand_more',
                  color: Theme.of(context).colorScheme.onSurface,
                  size: 24,
                ),
              ],
            ),
          ),
          if (_isExpanded) ...[
            SizedBox(height: 3.h),
            _buildAdvancedOption(
              'Group Notifications',
              'Combine similar notifications into groups',
              widget.groupNotifications,
              widget.onGroupingToggle,
              'group_work',
            ),
            SizedBox(height: 2.h),
            _buildSoundSelector(),
            SizedBox(height: 2.h),
            _buildAdvancedOption(
              'Vibration',
              'Enable vibration for notifications',
              widget.vibrationEnabled,
              widget.onVibrationToggle,
              'vibration',
            ),
            SizedBox(height: 3.h),
            _buildResetButton(),
          ],
        ],
      ),
    );
  }

  Widget _buildAdvancedOption(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
    String iconName,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            size: 20,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.7),
                      ),
                ),
              ],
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

  Widget _buildSoundSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CustomIconWidget(
              iconName: 'volume_up',
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.6),
              size: 20,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Notification Sound',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  Text(
                    'Choose your preferred notification sound',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.7),
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 1.h),
        Padding(
          padding: EdgeInsets.only(left: 8.w),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppTheme.getBorderColor(
                    Theme.of(context).brightness == Brightness.light),
                width: 1,
              ),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: widget.selectedSound,
                isExpanded: true,
                icon: CustomIconWidget(
                  iconName: 'keyboard_arrow_down',
                  color: Theme.of(context).colorScheme.onSurface,
                  size: 20,
                ),
                style: Theme.of(context).textTheme.bodyMedium,
                items: _soundOptions.map((String sound) {
                  return DropdownMenuItem<String>(
                    value: sound,
                    child: Row(
                      children: [
                        CustomIconWidget(
                          iconName:
                              sound == 'Silent' ? 'volume_off' : 'music_note',
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.6),
                          size: 16,
                        ),
                        SizedBox(width: 2.w),
                        Text(sound),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    widget.onSoundChange(newValue);
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResetButton() {
    return Container(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _showResetDialog(),
        icon: CustomIconWidget(
          iconName: 'refresh',
          color: AppTheme.getWarningColor(
              Theme.of(context).brightness == Brightness.light),
          size: 20,
        ),
        label: Text(
          'Reset to Defaults',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppTheme.getWarningColor(
                    Theme.of(context).brightness == Brightness.light),
                fontWeight: FontWeight.w500,
              ),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: AppTheme.getWarningColor(
                Theme.of(context).brightness == Brightness.light),
            width: 1,
          ),
          padding: EdgeInsets.symmetric(vertical: 1.5.h),
        ),
      ),
    );
  }

  void _showResetDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              CustomIconWidget(
                iconName: 'warning',
                color: AppTheme.getWarningColor(
                    Theme.of(context).brightness == Brightness.light),
                size: 24,
              ),
              SizedBox(width: 2.w),
              Text(
                'Reset Settings',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to reset all notification settings to their default values? This action cannot be undone.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Cancel',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.7),
                    ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                widget.onResetToDefaults();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.getWarningColor(
                    Theme.of(context).brightness == Brightness.light),
                foregroundColor: Colors.white,
              ),
              child: Text(
                'Reset',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ),
          ],
        );
      },
    );
  }
}
