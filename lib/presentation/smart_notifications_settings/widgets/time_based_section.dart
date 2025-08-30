import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class TimeBasedSection extends StatefulWidget {
  final bool morningDigest;
  final TimeOfDay morningDigestTime;
  final bool weekendSuggestions;
  final bool eventReminders;
  final List<String> reminderTimes;
  final Function(bool) onMorningDigestToggle;
  final Function(TimeOfDay) onMorningTimeChange;
  final Function(bool) onWeekendToggle;
  final Function(bool) onEventRemindersToggle;
  final Function(List<String>) onReminderTimesChange;

  const TimeBasedSection({
    super.key,
    required this.morningDigest,
    required this.morningDigestTime,
    required this.weekendSuggestions,
    required this.eventReminders,
    required this.reminderTimes,
    required this.onMorningDigestToggle,
    required this.onMorningTimeChange,
    required this.onWeekendToggle,
    required this.onEventRemindersToggle,
    required this.onReminderTimesChange,
  });

  @override
  State<TimeBasedSection> createState() => _TimeBasedSectionState();
}

class _TimeBasedSectionState extends State<TimeBasedSection> {
  final List<String> _availableReminderTimes = [
    '15 minutes before',
    '1 hour before',
    '1 day before',
    '1 week before',
  ];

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
                iconName: 'schedule',
                color: Theme.of(context).colorScheme.primary,
                size: 24,
              ),
              SizedBox(width: 3.w),
              Text(
                'Time-Based Notifications',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          _buildTimeOption(
            'Morning Digest',
            'Daily summary of your saved content',
            widget.morningDigest,
            widget.onMorningDigestToggle,
            'wb_sunny',
            showTimePicker: true,
          ),
          SizedBox(height: 2.h),
          _buildTimeOption(
            'Weekend Activity Suggestions',
            'Get recommendations for weekend plans',
            widget.weekendSuggestions,
            widget.onWeekendToggle,
            'weekend',
          ),
          SizedBox(height: 2.h),
          _buildEventRemindersSection(),
        ],
      ),
    );
  }

  Widget _buildTimeOption(
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
    String iconName, {
    bool showTimePicker = false,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Column(
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: iconName,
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
          if (showTimePicker && value) ...[
            SizedBox(height: 1.h),
            Padding(
              padding: EdgeInsets.only(left: 8.w),
              child: Row(
                children: [
                  Text(
                    'Time: ',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  GestureDetector(
                    onTap: () => _selectTime(context),
                    child: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        widget.morningDigestTime.format(context),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEventRemindersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CustomIconWidget(
              iconName: 'event',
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
                    'Event Advance Reminders',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  Text(
                    'Choose when to be reminded about upcoming events',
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
              value: widget.eventReminders,
              onChanged: widget.onEventRemindersToggle,
            ),
          ],
        ),
        if (widget.eventReminders) ...[
          SizedBox(height: 2.h),
          Padding(
            padding: EdgeInsets.only(left: 8.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reminder Times:',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                SizedBox(height: 1.h),
                Wrap(
                  spacing: 2.w,
                  runSpacing: 1.h,
                  children: _availableReminderTimes.map((time) {
                    final isSelected = widget.reminderTimes.contains(time);
                    return GestureDetector(
                      onTap: () => _toggleReminderTime(time),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                            horizontal: 3.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : AppTheme.getBorderColor(
                                    Theme.of(context).brightness ==
                                        Brightness.light),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          time,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color: isSelected
                                    ? Theme.of(context).colorScheme.onPrimary
                                    : Theme.of(context).colorScheme.onSurface,
                                fontWeight: isSelected
                                    ? FontWeight.w500
                                    : FontWeight.w400,
                              ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: widget.morningDigestTime,
    );
    if (picked != null) {
      widget.onMorningTimeChange(picked);
    }
  }

  void _toggleReminderTime(String time) {
    List<String> newTimes = List.from(widget.reminderTimes);
    if (newTimes.contains(time)) {
      newTimes.remove(time);
    } else {
      newTimes.add(time);
    }
    widget.onReminderTimesChange(newTimes);
  }
}
