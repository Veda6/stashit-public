import 'package:flutter/material.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';

/// Centralized snackbar helpers using `awesome_snackbar_content`.
/// This keeps a single place to adjust snackbar styling.

void _showAwesomeSnackBar(BuildContext context, String title, String message, ContentType type,
    {Duration? duration, bool clearCurrent = true, bool showCloseAction = false}) {
  if (clearCurrent) ScaffoldMessenger.of(context).hideCurrentSnackBar();

  final snackBar = SnackBar(
    elevation: 0,
    behavior: SnackBarBehavior.floating,
    backgroundColor: Colors.transparent,
    duration: duration ?? const Duration(seconds: 5),
    content: AwesomeSnackbarContent(title: title, message: message, contentType: type),
  );

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(snackBar);
}

void showSuccessSnackBar(BuildContext context, String title, String message, {Duration? duration, bool clearCurrent = true, bool showCloseAction = true}) {
  // default duration 5s and show a Close action so user can manually dismiss early
  _showAwesomeSnackBar(context, title, message, ContentType.success,
      duration: duration ?? const Duration(seconds: 5), clearCurrent: clearCurrent, showCloseAction: showCloseAction);
}

void showErrorSnackBar(BuildContext context, String title, String message, {Duration? duration, bool clearCurrent = true, bool showCloseAction = false}) {
  _showAwesomeSnackBar(context, title, message, ContentType.failure, duration: duration, clearCurrent: clearCurrent, showCloseAction: showCloseAction);
}

void showInfoSnackBar(BuildContext context, String title, String message, {Duration? duration, bool clearCurrent = true, bool showCloseAction = false}) {
  _showAwesomeSnackBar(context, title, message, ContentType.help, duration: duration, clearCurrent: clearCurrent, showCloseAction: showCloseAction);
}

void showCustomSnackBar(BuildContext context, AwesomeSnackbarContent contentWidget,
    {Duration? duration, bool clearCurrent = true, bool showCloseAction = false}) {
  if (clearCurrent) ScaffoldMessenger.of(context).hideCurrentSnackBar();
  final snackBar = SnackBar(
    elevation: 0,
    behavior: SnackBarBehavior.floating,
    backgroundColor: Colors.transparent,
    duration: duration ?? const Duration(seconds: 5),
    content: contentWidget,
    action: showCloseAction
        ? SnackBarAction(
            label: 'Close',
            onPressed: () => ScaffoldMessenger.of(context).hideCurrentSnackBar(),
            textColor: Colors.white,
          )
        : null,
  );
  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}
