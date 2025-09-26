import 'package:flutter/material.dart';
import 'global_navigator.dart';

class GlobalToastHandler {
  static void showError(String message) {
    final context = navigatorKey.currentState?.context;
    if (context == null) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static void showMessage(MessageType messageType, String message) {
    final context = navigatorKey.currentState?.context;
    if (context == null) return;

    Color backgroundColor = Colors.grey;
    if (messageType == MessageType.ERROR) {
      backgroundColor = Colors.red;
    } else if (messageType == MessageType.INFO) {
      backgroundColor = Colors.blue;
    } else if (messageType == MessageType.SUCCESS) {
      backgroundColor = Colors.green;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

enum MessageType { ERROR, SUCCESS, INFO }
