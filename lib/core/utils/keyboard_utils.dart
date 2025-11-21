import 'package:flutter/material.dart';

/// Utility functions for keyboard handling
class KeyboardUtils {
  /// Unfocus the current text field to hide the keyboard
  static void hideKeyboard(BuildContext context) {
    final currentFocus = FocusScope.of(context);
    if (!currentFocus.hasPrimaryFocus && currentFocus.focusedChild != null) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
  }
}
