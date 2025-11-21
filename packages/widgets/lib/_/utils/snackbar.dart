import 'package:flutter/material.dart';
import 'package:sanitize_html/sanitize_html.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

enum SnackBarStyle {
  success,
  error,
  info,
}

void showSnackBar(
  BuildContext context,
  String message, {
  SnackBarStyle style = SnackBarStyle.error,
}) {
  final Color backgroundColor;
  switch (style) {
    case SnackBarStyle.info:
      backgroundColor = Colors.blueGrey.shade700;
      break;
    case SnackBarStyle.success:
      backgroundColor = Colors.green;
      break;
    case SnackBarStyle.error:
      backgroundColor = Colors.red;
      break;
  }

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(sanitizeHtml(message), style: const TextStyle(color: Colors.white)),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
      action: SnackBarAction(
        label: 'OK',
        textColor: Colors.white,
        onPressed: () {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
        },
      ),
      backgroundColor: backgroundColor,
    ),
  );
}

void showError(BuildContext context, String message) {
  showSnackBar(context, message);
  Sentry.captureMessage(message, level: SentryLevel.error);
}
