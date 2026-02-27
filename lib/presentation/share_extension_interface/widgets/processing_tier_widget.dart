// lib/presentation/share_extension_interface/widgets/processing_tier_widget.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

enum ProcessingTier {
  none,
  quick,
  full,
  summarize,
}

class ProcessingTierWidget extends StatelessWidget {
  final ProcessingTier selectedTier;
  final ProcessingTier? autoDetectedTier;
  final ValueChanged<ProcessingTier> onTierChanged;
  final bool showSummarize; // Only show for documents/articles

  const ProcessingTierWidget({
    super.key,
    required this.selectedTier,
    required this.onTierChanged,
    this.autoDetectedTier,
    this.showSummarize = false,
  });

  @override
  Widget build(BuildContext context) {
    final tiers = [
      ProcessingTier.none,
      ProcessingTier.quick,
      ProcessingTier.full,
      if (showSummarize) ProcessingTier.summarize,
    ];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.tune_rounded,
                size: 20,
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
              SizedBox(width: 2.w),
              Text(
                'Processing Level',
                style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.5.h),
          Row(
            children: tiers.map((tier) {
            final isSelected = tier == selectedTier;
            final isAutoDetected = tier == autoDetectedTier;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 1.w),
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onTierChanged(tier);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.symmetric(vertical: 1.h),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.lightTheme.colorScheme.primary.withValues(
                          alpha: 0.08)
                          : AppTheme.lightTheme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.lightTheme.colorScheme.primary
                            : AppTheme.borderLight,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getTierIcon(tier),
                          size: 30,
                          color: isSelected
                              ? AppTheme.lightTheme.colorScheme.primary
                              : AppTheme.textPrimaryLight,
                        ),
                        SizedBox(height: 0.3.h),
                        Text(
                          _getTierName(tier),
                          style: AppTheme.lightTheme.textTheme.labelSmall
                              ?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? AppTheme.lightTheme.colorScheme.primary
                                : AppTheme.textPrimaryLight,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(height: 0.2.h),
                        Text(
                          _getTierDesc(tier),
                          style: AppTheme.lightTheme.textTheme.labelSmall
                              ?.copyWith(
                            fontSize: 12,
                            color: isSelected
                                ? AppTheme.lightTheme.colorScheme.primary
                                .withValues(alpha: 0.7)
                                : AppTheme.textSecondaryLight,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (isAutoDetected) ...[
                          SizedBox(height: 0.3.h),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 1.5.w, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'AUTO',
                              style: TextStyle(
                                fontSize: 7,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
          ),
        ],
      ),
    );
  }

  IconData _getTierIcon(ProcessingTier tier) {
    switch (tier) {
      case ProcessingTier.none:
        return Icons.bookmark_border_rounded;
      case ProcessingTier.quick:
        return Icons.sell_outlined;
      case ProcessingTier.full:
        return Icons.search_rounded;
      case ProcessingTier.summarize:
        return Icons.summarize_rounded;
    }
  }

  String _getTierName(ProcessingTier tier) {
    switch (tier) {
      case ProcessingTier.none:
        return 'Save Only';
      case ProcessingTier.quick:
        return 'Categorize';
      case ProcessingTier.full:
        return 'Full Extract';
      case ProcessingTier.summarize:
        return 'Summarize';
    }
  }

  String _getTierDesc(ProcessingTier tier) {
    switch (tier) {
      case ProcessingTier.none:
        return 'Instant';
      case ProcessingTier.quick:
        return 'Summary + tags';
      case ProcessingTier.full:
        return 'Deep analysis';
      case ProcessingTier.summarize:
        return 'Key points';
    }
  }

  static String tierToApiString(ProcessingTier tier) {
    switch (tier) {
      case ProcessingTier.none:
        return 'NONE';
      case ProcessingTier.quick:
        return 'QUICK';
      case ProcessingTier.full:
        return 'FULL';
      case ProcessingTier.summarize:
        return 'SUMMARIZE';
    }
  }

  /// Smart auto-detection based on URL pattern
  static ProcessingTier detectTierForUrl(String? url) {
    if (url == null || url.isEmpty) return ProcessingTier.full;

    final lower = url.toLowerCase();

    // Video platforms → Full Extract
    if (lower.contains('youtube.com') || lower.contains('youtu.be') ||
        lower.contains('instagram.com') || lower.contains('tiktok.com') ||
        lower.contains('facebook.com/share/r') ||
        lower.contains('facebook.com/reel')) {
      return ProcessingTier.full;
    }

    // Document/article platforms → Save Only
    if (lower.contains('medium.com') || lower.contains('dev.to') ||
        lower.contains('stackoverflow.com') || lower.contains('github.com') ||
        lower.endsWith('.pdf')) {
      return ProcessingTier.none;
    }

    // News → Quick categorize
    if (lower.contains('news') || lower.contains('bbc.') ||
        lower.contains('cnn.') || lower.contains('reuters.')) {
      return ProcessingTier.quick;
    }

    // Default
    return ProcessingTier.full;
  }

  /// Detect if summarize option should be shown
  static bool shouldShowSummarize(String? url, bool isFile) {
    if (isFile) return true;
    if (url == null) return false;
    final lower = url.toLowerCase();
    return lower.endsWith('.pdf') || lower.contains('medium.com') ||
        lower.contains('dev.to') || lower.contains('substack.com') ||
        lower.contains('notion.so');
  }
}

