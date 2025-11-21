import "package:flutter/material.dart";

class MaterialTheme {
  // Use the bundled Aviator regular font for all text styles and provide
  // base font sizes so `TextTheme.apply(fontSizeDelta: ...)` can safely
  // increase sizes globally without triggering an assertion.
  // Make sure `assets/fonts/aviator-regular.ttf` is declared in pubspec.yaml
  final textTheme = const TextTheme(
    displayLarge: TextStyle(fontFamily: 'Aviator', fontSize: 57.0),
    displayMedium: TextStyle(fontFamily: 'Aviator', fontSize: 45.0),
    displaySmall: TextStyle(fontFamily: 'Aviator', fontSize: 36.0),
    headlineLarge: TextStyle(fontFamily: 'Aviator', fontSize: 32.0),
    headlineMedium: TextStyle(fontFamily: 'Aviator', fontSize: 28.0),
    headlineSmall: TextStyle(fontFamily: 'Aviator', fontSize: 24.0),
    titleLarge: TextStyle(fontFamily: 'Aviator', fontSize: 26.0),
    titleMedium: TextStyle(fontFamily: 'Aviator', fontSize: 22.0),
    titleSmall: TextStyle(fontFamily: 'Aviator', fontSize: 16.0),
    bodyLarge: TextStyle(fontFamily: 'Aviator', fontSize: 16.0),
    bodyMedium: TextStyle(fontFamily: 'Aviator', fontSize: 14.0),
    bodySmall: TextStyle(fontFamily: 'Aviator', fontSize: 12.0),
    labelLarge: TextStyle(fontFamily: 'Aviator', fontSize: 14.0), // For buttons/CTAs
    labelMedium: TextStyle(fontFamily: 'Aviator', fontSize: 12.0),
    labelSmall: TextStyle(fontFamily: 'Aviator', fontSize: 11.0),
  );

  MaterialTheme();

  static ColorScheme lightScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xffa80000),
      surfaceTint: Color(0xffd30000),
      onPrimary: Color(0xffffffff),
      primaryContainer: Color(0xff912f3c),
      onPrimaryContainer: Color(0xffffb1b5),
      secondary: Color(0xff725c00),
      onSecondary: Color(0xffffffff),
      secondaryContainer: Color(0xffffd000),
      onSecondaryContainer: Color(0xff6f5a00),
      tertiary: Color(0xff70008b),
      onTertiary: Color(0xffffffff),
      tertiaryContainer: Color(0xff8e24aa),
      onTertiaryContainer: Color(0xfff7bcff),
      error: Color(0xffba1a1a),
      onError: Color(0xffffffff),
      errorContainer: Color(0xffffdad6),
      onErrorContainer: Color(0xff93000a),
      surface: Color(0xfff9f9f9),
      onSurface: Color(0xff1b1b1b),
      onSurfaceVariant: Color(0xff444748),
      outline: Color(0xff747878),
      outlineVariant: Color(0xffc4c7c8),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xff303030),
      inversePrimary: Color(0xffffb2b7),
      primaryFixed: Color(0xffffdadb),
      onPrimaryFixed: Color(0xff40000d),
      primaryFixedDim: Color(0xffffb2b7),
      onPrimaryFixedVariant: Color(0xff822432),
      secondaryFixed: Color(0xffffe082),
      onSecondaryFixed: Color(0xff231b00),
      secondaryFixedDim: Color(0xffeec200),
      onSecondaryFixedVariant: Color(0xff564500),
      tertiaryFixed: Color(0xfffdd6ff),
      onTertiaryFixed: Color(0xff340042),
      tertiaryFixedDim: Color(0xfff3aeff),
      onTertiaryFixedVariant: Color(0xff790096),
      surfaceDim: Color(0xffdadada),
      surfaceBright: Color(0xfff9f9f9),
      surfaceContainerLowest: Color(0xffffffff),
      surfaceContainerLow: Color(0xfff3f3f3),
      surfaceContainer: Color(0xffeeeeee),
      surfaceContainerHigh: Color(0xffe8e8e8),
      surfaceContainerHighest: Color(0xffe2e2e2),
    );
  }

  ThemeData light() {
    return theme(lightScheme());
  }

  static ColorScheme lightMediumContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xffa80000),
      surfaceTint: Color(0xffd30000),
      onPrimary: Color(0xffffffff),
      primaryContainer: Color(0xff912f3c),
      onPrimaryContainer: Color(0xfffff0ef),
      secondary: Color(0xff433500),
      onSecondary: Color(0xffffffff),
      secondaryContainer: Color(0xff846a00),
      onSecondaryContainer: Color(0xffffffff),
      tertiary: Color(0xff5e0076),
      onTertiary: Color(0xffffffff),
      tertiaryContainer: Color(0xff8e24aa),
      onTertiaryContainer: Color(0xffffffff),
      error: Color(0xff740006),
      onError: Color(0xffffffff),
      errorContainer: Color(0xffcf2c27),
      onErrorContainer: Color(0xffffffff),
      surface: Color(0xfff9f9f9),
      onSurface: Color(0xff111111),
      onSurfaceVariant: Color(0xff333738),
      outline: Color(0xff4f5354),
      outlineVariant: Color(0xff6a6e6e),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xff303030),
      inversePrimary: Color(0xffffb2b7),
      primaryFixed: Color(0xffb44a55),
      onPrimaryFixed: Color(0xffffffff),
      primaryFixedDim: Color(0xff95323f),
      onPrimaryFixedVariant: Color(0xffffffff),
      secondaryFixed: Color(0xff846a00),
      onSecondaryFixed: Color(0xffffffff),
      secondaryFixedDim: Color(0xff675300),
      onSecondaryFixedVariant: Color(0xffffffff),
      tertiaryFixed: Color(0xffa53ec0),
      onTertiaryFixed: Color(0xffffffff),
      tertiaryFixedDim: Color(0xff891ea6),
      onTertiaryFixedVariant: Color(0xffffffff),
      surfaceDim: Color(0xffc6c6c6),
      surfaceBright: Color(0xfff9f9f9),
      surfaceContainerLowest: Color(0xffffffff),
      surfaceContainerLow: Color(0xfff3f3f3),
      surfaceContainer: Color(0xffe8e8e8),
      surfaceContainerHigh: Color(0xffdddddd),
      surfaceContainerHighest: Color(0xffd1d1d1),
    );
  }

  ThemeData lightMediumContrast() {
    return theme(lightMediumContrastScheme());
  }

  static ColorScheme lightHighContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xffa80000),
      surfaceTint: Color(0xffd30000),
      onPrimary: Color(0xffffffff),
      primaryContainer: Color(0xff852634),
      onPrimaryContainer: Color(0xffffffff),
      secondary: Color(0xff372b00),
      onSecondary: Color(0xffffffff),
      secondaryContainer: Color(0xff594700),
      onSecondaryContainer: Color(0xffffffff),
      tertiary: Color(0xff4e0062),
      onTertiary: Color(0xffffffff),
      tertiaryContainer: Color(0xff7c0599),
      onTertiaryContainer: Color(0xffffffff),
      error: Color(0xff600004),
      onError: Color(0xffffffff),
      errorContainer: Color(0xff98000a),
      onErrorContainer: Color(0xffffffff),
      surface: Color(0xfff9f9f9),
      onSurface: Color(0xff000000),
      onSurfaceVariant: Color(0xff000000),
      outline: Color(0xff292d2d),
      outlineVariant: Color(0xff464a4a),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xff303030),
      inversePrimary: Color(0xffffb2b7),
      primaryFixed: Color(0xff852634),
      onPrimaryFixed: Color(0xffffffff),
      primaryFixedDim: Color(0xff660e1f),
      onPrimaryFixedVariant: Color(0xffffffff),
      secondaryFixed: Color(0xff594700),
      onSecondaryFixed: Color(0xffffffff),
      secondaryFixedDim: Color(0xff3e3100),
      onSecondaryFixedVariant: Color(0xffffffff),
      tertiaryFixed: Color(0xff7c0599),
      onTertiaryFixed: Color(0xffffffff),
      tertiaryFixedDim: Color(0xff59006f),
      onTertiaryFixedVariant: Color(0xffffffff),
      surfaceDim: Color(0xffb9b9b9),
      surfaceBright: Color(0xfff9f9f9),
      surfaceContainerLowest: Color(0xffffffff),
      surfaceContainerLow: Color(0xfff1f1f1),
      surfaceContainer: Color(0xffe2e2e2),
      surfaceContainerHigh: Color(0xffd4d4d4),
      surfaceContainerHighest: Color(0xffc6c6c6),
    );
  }

  ThemeData lightHighContrast() {
    return theme(lightHighContrastScheme());
  }

  static ColorScheme darkScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xffa80000),
      surfaceTint: Color(0xffd30000),
      onPrimary: Color(0xff630b1d),
      primaryContainer: Color(0xff912f3c),
      onPrimaryContainer: Color(0xffffb1b5),
      secondary: Color(0xfffff0cc),
      onSecondary: Color(0xff3c2f00),
      secondaryContainer: Color(0xffffd000),
      onSecondaryContainer: Color(0xff6f5a00),
      tertiary: Color(0xfff3aeff),
      onTertiary: Color(0xff55006a),
      tertiaryContainer: Color(0xff8e24aa),
      onTertiaryContainer: Color(0xfff7bcff),
      error: Color(0xffffb4ab),
      onError: Color(0xff690005),
      errorContainer: Color(0xff93000a),
      onErrorContainer: Color(0xffffdad6),
      surface: Color(0xff131313),
      onSurface: Color(0xffe2e2e2),
      onSurfaceVariant: Color(0xffc4c7c8),
      outline: Color(0xff8e9192),
      outlineVariant: Color(0xff444748),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xffe2e2e2),
      inversePrimary: Color(0xffa13b48),
      primaryFixed: Color(0xffffdadb),
      onPrimaryFixed: Color(0xff40000d),
      primaryFixedDim: Color(0xffffb2b7),
      onPrimaryFixedVariant: Color(0xff822432),
      secondaryFixed: Color(0xffffe082),
      onSecondaryFixed: Color(0xff231b00),
      secondaryFixedDim: Color(0xffeec200),
      onSecondaryFixedVariant: Color(0xff564500),
      tertiaryFixed: Color(0xfffdd6ff),
      onTertiaryFixed: Color(0xff340042),
      tertiaryFixedDim: Color(0xfff3aeff),
      onTertiaryFixedVariant: Color(0xff790096),
      surfaceDim: Color(0xff131313),
      surfaceBright: Color(0xff393939),
      surfaceContainerLowest: Color(0xff0e0e0e),
      surfaceContainerLow: Color(0xff1b1b1b),
      surfaceContainer: Color(0xff1f1f1f),
      surfaceContainerHigh: Color(0xff2a2a2a),
      surfaceContainerHighest: Color(0xff353535),
    );
  }

  ThemeData dark() {
    return theme(darkScheme());
  }

  static ColorScheme darkMediumContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xffa80000),
      surfaceTint: Color(0xffd30000),
      onPrimary: Color(0xff530014),
      primaryContainer: Color(0xffe16c77),
      onPrimaryContainer: Color(0xff000000),
      secondary: Color(0xfffff0cc),
      onSecondary: Color(0xff3c2f00),
      secondaryContainer: Color(0xffffd000),
      onSecondaryContainer: Color(0xff4e3e00),
      tertiary: Color(0xfffbceff),
      onTertiary: Color(0xff440056),
      tertiaryContainer: Color(0xffce64e8),
      onTertiaryContainer: Color(0xff000000),
      error: Color(0xffffd2cc),
      onError: Color(0xff540003),
      errorContainer: Color(0xffff5449),
      onErrorContainer: Color(0xff000000),
      surface: Color(0xff131313),
      onSurface: Color(0xffffffff),
      onSurfaceVariant: Color(0xffdadddd),
      outline: Color(0xffafb2b3),
      outlineVariant: Color(0xff8d9191),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xffe2e2e2),
      inversePrimary: Color(0xff842533),
      primaryFixed: Color(0xffffdadb),
      onPrimaryFixed: Color(0xff2d0007),
      primaryFixedDim: Color(0xffffb2b7),
      onPrimaryFixedVariant: Color(0xff6b1222),
      secondaryFixed: Color(0xffffe082),
      onSecondaryFixed: Color(0xff171000),
      secondaryFixedDim: Color(0xffeec200),
      onSecondaryFixedVariant: Color(0xff433500),
      tertiaryFixed: Color(0xfffdd6ff),
      onTertiaryFixed: Color(0xff23002e),
      tertiaryFixedDim: Color(0xfff3aeff),
      onTertiaryFixedVariant: Color(0xff5e0076),
      surfaceDim: Color(0xff131313),
      surfaceBright: Color(0xff444444),
      surfaceContainerLowest: Color(0xff070707),
      surfaceContainerLow: Color(0xff1d1d1d),
      surfaceContainer: Color(0xff282828),
      surfaceContainerHigh: Color(0xff323232),
      surfaceContainerHighest: Color(0xff3e3e3e),
    );
  }

  ThemeData darkMediumContrast() {
    return theme(darkMediumContrastScheme());
  }

  static ColorScheme darkHighContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xffa80000),
      surfaceTint: Color(0xffd30000),
      onPrimary: Color(0xff000000),
      primaryContainer: Color(0xffffadb1),
      onPrimaryContainer: Color(0xff210004),
      secondary: Color(0xfffff0cc),
      onSecondary: Color(0xff000000),
      secondaryContainer: Color(0xffffd000),
      onSecondaryContainer: Color(0xff281f00),
      tertiary: Color(0xffffeafd),
      onTertiary: Color(0xff000000),
      tertiaryContainer: Color(0xfff2a8ff),
      onTertiaryContainer: Color(0xff1a0023),
      error: Color(0xffffece9),
      onError: Color(0xff000000),
      errorContainer: Color(0xffffaea4),
      onErrorContainer: Color(0xff220001),
      surface: Color(0xff131313),
      onSurface: Color(0xffffffff),
      onSurfaceVariant: Color(0xffffffff),
      outline: Color(0xffeef0f1),
      outlineVariant: Color(0xffc0c3c4),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xffe2e2e2),
      inversePrimary: Color(0xff842533),
      primaryFixed: Color(0xffffdadb),
      onPrimaryFixed: Color(0xff000000),
      primaryFixedDim: Color(0xffffb2b7),
      onPrimaryFixedVariant: Color(0xff2d0007),
      secondaryFixed: Color(0xffffe082),
      onSecondaryFixed: Color(0xff000000),
      secondaryFixedDim: Color(0xffeec200),
      onSecondaryFixedVariant: Color(0xff171000),
      tertiaryFixed: Color(0xfffdd6ff),
      onTertiaryFixed: Color(0xff000000),
      tertiaryFixedDim: Color(0xfff3aeff),
      onTertiaryFixedVariant: Color(0xff23002e),
      surfaceDim: Color(0xff131313),
      surfaceBright: Color(0xff505050),
      surfaceContainerLowest: Color(0xff000000),
      surfaceContainerLow: Color(0xff1f1f1f),
      surfaceContainer: Color(0xff303030),
      surfaceContainerHigh: Color(0xff3b3b3b),
      surfaceContainerHighest: Color(0xff474747),
    );
  }

  ThemeData darkHighContrast() {
    return theme(darkHighContrastScheme());
  }

  ThemeData theme(ColorScheme colorScheme) => ThemeData(
        useMaterial3: true,
        brightness: colorScheme.brightness,
        colorScheme: colorScheme,
        // Apply color and increase font sizes globally by 2.0
        textTheme: textTheme.apply(
          bodyColor: colorScheme.onSurface,
          displayColor: colorScheme.onSurface,
          fontSizeDelta: 2.0,
        ),
        scaffoldBackgroundColor: colorScheme.surface,
        canvasColor: colorScheme.surface,

        // Add consistent card theme
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: colorScheme.outline.withAlpha(51),
              width: 1,
            ),
          ),
          color: colorScheme.surfaceContainer,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),

        // Improved input decoration for better visibility
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: colorScheme.brightness == Brightness.dark
              ? colorScheme.surfaceContainer.withAlpha(179)
              : colorScheme.surfaceContainer.withAlpha(128),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.0),
            borderSide: BorderSide(color: colorScheme.outline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.0),
            borderSide: BorderSide(color: colorScheme.outline.withAlpha(179)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.0),
            borderSide: BorderSide(color: colorScheme.primary, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.0),
            borderSide: BorderSide(color: colorScheme.error, width: 1),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16.0),
            borderSide: BorderSide(color: colorScheme.error, width: 2),
          ),
          labelStyle: TextStyle(
            color: colorScheme.onSurface.withAlpha(204),
            fontWeight: FontWeight.w500,
          ),
          hintStyle: TextStyle(
            color: colorScheme.onSurface.withAlpha(204),
          ),
          prefixIconColor: colorScheme.onSurfaceVariant,
          suffixIconColor: colorScheme.onSurfaceVariant,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),

        // Add consistent elevated button theme
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          ),
        ),

        // Add consistent text button theme
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: colorScheme.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          ),
        ),

        // Add consistent icon theme
        iconTheme: IconThemeData(
          color: colorScheme.onSurface,
          size: 24,
        ),

        // Add consistent appbar theme
        appBarTheme: AppBarTheme(
          backgroundColor: colorScheme.surface,
          foregroundColor: colorScheme.onSurface,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: textTheme.titleLarge?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
      );

  List<ExtendedColor> get extendedColors => [];
}

class ExtendedColor {
  final Color seed, value;
  final ColorFamily light;
  final ColorFamily lightHighContrast;
  final ColorFamily lightMediumContrast;
  final ColorFamily dark;
  final ColorFamily darkHighContrast;
  final ColorFamily darkMediumContrast;

  const ExtendedColor({
    required this.seed,
    required this.value,
    required this.light,
    required this.lightHighContrast,
    required this.lightMediumContrast,
    required this.dark,
    required this.darkHighContrast,
    required this.darkMediumContrast,
  });
}

class ColorFamily {
  const ColorFamily({
    required this.color,
    required this.onColor,
    required this.colorContainer,
    required this.onColorContainer,
  });

  final Color color;
  final Color onColor;
  final Color colorContainer;
  final Color onColorContainer;
}
