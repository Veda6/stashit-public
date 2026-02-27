import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Centralized snackbar helpers using the app's Contextual Minimalism design.
/// Displayed at the top of the screen with left colored accent strip + elevated shadow.

enum _SnackType { success, error, info }

void _showAppSnackBar(
  BuildContext context,
  String title,
  String message,
  _SnackType type, {
  Duration? duration,
  bool clearCurrent = true,
}) {
  // Hide any existing material snackbar
  if (clearCurrent) ScaffoldMessenger.of(context).hideCurrentSnackBar();

  Color accentColor;
  IconData icon;
  switch (type) {
    case _SnackType.success:
      accentColor = AppTheme.successLight;
      icon = Icons.check_circle_rounded;
      break;
    case _SnackType.error:
      accentColor = AppTheme.errorLight;
      icon = Icons.error_rounded;
      break;
    case _SnackType.info:
      accentColor = AppTheme.primaryLight;
      icon = Icons.info_rounded;
      break;
  }

  final overlay = Overlay.of(context);
  late OverlayEntry entry;
  final animController = AnimationController(
    vsync: overlay,
    duration: const Duration(milliseconds: 300),
  );
  final slideAnim = Tween<Offset>(
    begin: const Offset(0, -1),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: animController, curve: Curves.easeOutCubic));
  final fadeAnim = Tween<double>(begin: 0.0, end: 1.0)
      .animate(CurvedAnimation(parent: animController, curve: Curves.easeOut));

  void removeEntry() {
    animController.reverse().then((_) {
      if (entry.mounted) entry.remove();
      animController.dispose();
    });
  }

  entry = OverlayEntry(
    builder: (ctx) => Positioned(
      top: MediaQuery.of(ctx).padding.top + 8,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: slideAnim,
        child: FadeTransition(
          opacity: fadeAnim,
          child: Material(
            color: Colors.transparent,
            child: GestureDetector(
              onVerticalDragEnd: (details) {
                if (details.velocity.pixelsPerSecond.dy < -100) {
                  removeEntry();
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 16,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Left accent strip
                        Container(
                          width: 4,
                          decoration: BoxDecoration(
                            color: accentColor,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(12),
                              bottomLeft: Radius.circular(12),
                            ),
                          ),
                        ),
                        // Content
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: accentColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    icon,
                                    color: accentColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        title,
                                        style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: AppTheme.textPrimaryLight,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        message,
                                        style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                                          color: AppTheme.textSecondaryLight,
                                          fontWeight: FontWeight.w400,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: removeEntry,
                                  child: Icon(
                                    Icons.close_rounded,
                                    color: AppTheme.textSecondaryLight.withValues(alpha: 0.5),
                                    size: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  overlay.insert(entry);
  animController.forward();

  // Auto-dismiss after duration
  Future.delayed(duration ?? const Duration(seconds: 4), () {
    if (entry.mounted) removeEntry();
  });
}

void showSuccessSnackBar(BuildContext context, String title, String message,
    {Duration? duration, bool clearCurrent = true, bool showCloseAction = true}) {
  _showAppSnackBar(context, title, message, _SnackType.success,
      duration: duration, clearCurrent: clearCurrent);
}

void showErrorSnackBar(BuildContext context, String title, String message,
    {Duration? duration, bool clearCurrent = true, bool showCloseAction = false}) {
  _showAppSnackBar(context, title, message, _SnackType.error,
      duration: duration, clearCurrent: clearCurrent);
}

void showInfoSnackBar(BuildContext context, String title, String message,
    {Duration? duration, bool clearCurrent = true, bool showCloseAction = false}) {
  _showAppSnackBar(context, title, message, _SnackType.info,
      duration: duration, clearCurrent: clearCurrent);
}
