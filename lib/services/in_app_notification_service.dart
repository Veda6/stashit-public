import 'dart:async';
import 'package:flutter/material.dart';

/// Model class for in-app notification data
class InAppNotification {
  final String id;
  final String title;
  final String message;
  final String? actionText;
  final String? mediaContentId;
  final VoidCallback? onAction;
  final DateTime createdAt;

  InAppNotification({
    required this.id,
    required this.title,
    required this.message,
    this.actionText,
    this.mediaContentId,
    this.onAction,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}

/// Service to manage in-app notifications displayed while the app is in foreground
class InAppNotificationService extends ChangeNotifier {
  static final InAppNotificationService _instance = InAppNotificationService._internal();

  factory InAppNotificationService() => _instance;

  InAppNotificationService._internal();

  static InAppNotificationService get instance => _instance;

  InAppNotification? _currentNotification;
  Timer? _autoDismissTimer;

  InAppNotification? get currentNotification => _currentNotification;

  bool get hasNotification => _currentNotification != null;

  /// Show an in-app notification banner
  void showNotification({
    required String title,
    required String message,
    String? actionText,
    String? mediaContentId,
    VoidCallback? onAction,
    Duration autoDismissAfter = const Duration(seconds: 10),
  }) {
    // Cancel any existing timer
    _autoDismissTimer?.cancel();

    _currentNotification = InAppNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      actionText: actionText,
      mediaContentId: mediaContentId,
      onAction: onAction,
    );

    notifyListeners();

    // Auto-dismiss after specified duration
    if (autoDismissAfter.inSeconds > 0) {
      _autoDismissTimer = Timer(autoDismissAfter, () {
        dismiss();
      });
    }
  }

  /// Dismiss the current notification
  void dismiss() {
    _autoDismissTimer?.cancel();
    _currentNotification = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    super.dispose();
  }
}
