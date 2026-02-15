import 'package:flutter/material.dart';
import 'global_navigator.dart';
import 'package:saveitai/widgets/snackbar_helper.dart';

class GlobalToastHandler {
  static void showError(String message) {
    final context = navigatorKey.currentState?.context;
    if (context == null) return;

    showErrorSnackBar(context, 'Error', message);
  }

  static void showMessage(MessageType messageType, String message) {
    final context = navigatorKey.currentState?.context;
    if (context == null) return;

    // Map MessageType to helper function
    switch (messageType) {
      case MessageType.ERROR:
        showErrorSnackBar(context, 'Error', message);
        break;
      case MessageType.SUCCESS:
        showSuccessSnackBar(context, 'Success', message);
        break;
      case MessageType.INFO:
      default:
        showInfoSnackBar(context, 'Info', message);
        break;
    }
  }
}

enum MessageType { ERROR, SUCCESS, INFO }
