// lib/presentation/ai_planner/widgets/chat_message_bubble.dart

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../models/plan.dart';
import '../models/chat_message.dart';

class ChatMessageBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onPlanTap;
  final Function(String)? onSavePlan;

  const ChatMessageBubble({
    Key? key,
    required this.message,
    this.onPlanTap,
    this.onSavePlan,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isUser = message.type == MessageType.user;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            _buildChatbotBubble(),
            SizedBox(width: 2.w),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  decoration: BoxDecoration(
                    color: isUser ? AppTheme.lightTheme.colorScheme.primary : AppTheme.lightTheme.colorScheme.surface,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                      bottomLeft: isUser ? Radius.circular(16) : Radius.circular(4),
                      bottomRight: isUser ? Radius.circular(4) : Radius.circular(16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.content,
                        style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: isUser ? Colors.white : AppTheme.lightTheme.colorScheme.onSurface,
                        ),
                      ),
                      if (message.status == MessageStatus.sending) ...[
                        SizedBox(height: 1.h),
                        SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: isUser ? Colors.white70 : AppTheme.lightTheme.colorScheme.primary,
                          ),
                        ),
                      ],
                      if (message.status == MessageStatus.error) ...[
                        SizedBox(height: 1.h),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.error_outline, size: 14, color: Colors.red),
                            SizedBox(width: 1.w),
                            Text(
                              'Failed to send',
                              style: TextStyle(color: Colors.red, fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                // Plan card if attached
                if (message.plan != null) ...[
                  SizedBox(height: 1.h),
                  _buildPlanPreview(context, message.plan!),
                ],
                // Timestamp
                Padding(
                  padding: EdgeInsets.only(top: 0.5.h),
                  child: Text(
                    _formatTime(message.timestamp),
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      fontSize: 10.sp,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isUser) SizedBox(width: 2.w),
        ],
      ),
    );
  }

  Widget _buildChatbotBubble() {
    return Container(
      width: 40,
      height: 40,
      child: Image.asset(
        'assets/icons/logo.png',
        width: 40,
        height: 40,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.lightTheme.colorScheme.primary,
                  AppTheme.lightTheme.colorScheme.secondary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: 20,
            ),
          );
        },
      ),
    );
  }

  Widget _buildPlanPreview(BuildContext context, Plan plan) {
    return GestureDetector(
      onTap: onPlanTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.2),
          ),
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
            Row(
              children: [
                Icon(
                  Icons.map_outlined,
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 20,
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: Text(
                    plan.title,
                    style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
            SizedBox(height: 1.h),
            Text(
              plan.description ?? '',
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 1.5.h),
            // Plan summary chips
            Wrap(
              spacing: 2.w,
              runSpacing: 1.h,
              children: [
                _buildInfoChip(
                  '${plan.numberOfDays} ${plan.numberOfDays == 1 ? 'day' : 'days'}',
                  Icons.calendar_today,
                ),
                if (plan.activityBlocks.isNotEmpty)
                  _buildInfoChip(
                    '${plan.activityBlocks.length} ${plan.activityBlocks.length == 1 ? 'stop' : 'stops'}',
                    Icons.location_on_outlined,
                  ),
                if (plan.context?.budget != null && plan.context!.budget!.formatted.isNotEmpty)
                  _buildInfoChip(
                    plan.context!.budget!.formatted,
                    Icons.attach_money,
                  ),
                if (plan.context?.weather != null)
                  _buildInfoChip(
                    plan.context!.weather!.displayText,
                    Icons.wb_sunny_outlined,
                  ),
              ],
            ),
            SizedBox(height: 1.5.h),
            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onPlanTap,
                    icon: Icon(Icons.visibility_outlined, size: 18),
                    label: Text('View Details'),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 1.h),
                      side: BorderSide(
                        color: AppTheme.lightTheme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => onSavePlan?.call(plan.id),
                    icon: Icon(Icons.bookmark_border, size: 18),
                    label: Text('Save Plan'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 1.h),
                      backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip(String label, IconData icon) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 45.w),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: AppTheme.lightTheme.colorScheme.primary,
            ),
            SizedBox(width: 1.w),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: AppTheme.lightTheme.colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$hour12:$minute $period';
  }
}
