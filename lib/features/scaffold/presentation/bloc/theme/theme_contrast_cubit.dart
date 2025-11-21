import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/configs/theme/theme.dart';

/// Enum to define the available themes
enum ThemeType {
  defaultTheme,
  mediumContrast,
  highContrast,
}

/// Cubit to manage theme state using Material 3
class ThemeContrastCubit extends Cubit<ThemeType> {
  final MaterialTheme _theme = MaterialTheme();

  ThemeContrastCubit() : super(ThemeType.defaultTheme);

  /// Updates the current theme
  void setTheme(ThemeType themeType) => emit(themeType);

  /// Returns the dark theme based on the current state
  ThemeData getDarkTheme() {
    switch (state) {
      case ThemeType.defaultTheme:
        return _theme.dark();
      case ThemeType.mediumContrast:
        return _theme.darkMediumContrast();
      case ThemeType.highContrast:
        return _theme.darkHighContrast();
    }
  }
}
