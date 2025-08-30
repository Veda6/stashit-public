import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class DoNotDisturbSection extends StatefulWidget {
  final bool respectSystemDnd;
  final bool customQuietHours;
  final TimeOfDay quietStartTime;
  final TimeOfDay quietEndTime;
  final Function(bool) onSystemDndToggle;
  final Function(bool) onQuietHoursToggle;
  final Function(TimeOfDay) onQuietStartChange;
  final Function(TimeOfDay) onQuietEndChange;

  const DoNotDisturbSection({
    super.key,
    required this.respectSystemDnd,
    required this.customQuietHours,
    required this.quietStartTime,
    required this.quietEndTime,
    required this.onSystemDndToggle,
    required this.onQuietHoursToggle,
    required this.onQuietStartChange,
    required this.onQuietEndChange,
  });

  @override
  State<DoNotDisturbSection> createState() => _DoNotDisturbSectionState();
}

class _DoNotDisturbSectionState extends State<DoNotDisturbSection> {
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
          Row(
            children: [
              CustomIconWidget(
                iconName: 'do_not_disturb',
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
              SizedBox(width: 3.w),
              Text(
                'Do Not Disturb',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          _buildDndOption(
            'Respect System Settings',
            'Follow device Do Not Disturb settings',
            widget.respectSystemDnd,
            widget.onSystemDndToggle,
            'phone_android',
          ),
          SizedBox(height: 2.h),
          _buildQuietHoursSection(),
        ],
      ),
    );
  }

  Widget _buildDndOption(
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

  Widget _buildQuietHoursSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CustomIconWidget(
              iconName: 'bedtime',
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
                    'Custom Quiet Hours',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  Text(
                    'Set specific hours to pause notifications',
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
              value: widget.customQuietHours,
              onChanged: widget.onQuietHoursToggle,
            ),
          ],
        ),
        if (widget.customQuietHours) ...[
          SizedBox(height: 2.h),
          Padding(
            padding: EdgeInsets.only(left: 8.w),
            child: Column(
              children: [
                _buildTimeSelector(
                  'Start Time',
                  widget.quietStartTime,
                  (time) => widget.onQuietStartChange(time),
                ),
                SizedBox(height: 1.h),
                _buildTimeSelector(
                  'End Time',
                  widget.quietEndTime,
                  (time) => widget.onQuietEndChange(time),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTimeSelector(
    String label,
    TimeOfDay time,
    Function(TimeOfDay) onTimeChange,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 20.w,
          child: Text(
            '$label:',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        GestureDetector(
          onTap: () => _selectTime(context, time, onTimeChange),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
            decoration: BoxDecoration(
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary,
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  time.format(context),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                ),
                SizedBox(width: 2.w),
                CustomIconWidget(
                  iconName: 'access_time',
                  color: Theme.of(context).colorScheme.primary,
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _selectTime(
    BuildContext context,
    TimeOfDay currentTime,
    Function(TimeOfDay) onTimeChange,
  ) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: currentTime,
    );
    if (picked != null) {
      onTimeChange(picked);
    }
  }
}
