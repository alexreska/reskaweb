import 'dart:ui';

/// The primitive color palette for the JetLag application.
///
/// This class defines the core colors used to generate the Material 3 [ColorScheme].
/// Use [Theme.of(context).colorScheme] for UI implementation to ensure
/// support for light/dark modes and dynamic theming.
///
/// These constants should only be used when defining the theme or when
/// a specific, static color is absolutely required (e.g., brand assets).
class Palette {
  const Palette._();

  // Primary Brand Colors (Red)
  static const Color jetLagRed = Color(0xFFA80000);
  static const Color jetLagRedLight = Color(0xFFD30000); // surfaceTint
  static const Color jetLagRedContainer = Color(0xFF912F3C);
  static const Color jetLagRedOnContainer = Color(0xFFFFB1B5);

  // Secondary Brand Colors (Gold/Brown)
  static const Color jetLagGold = Color(0xFF725C00);
  static const Color jetLagGoldContainer = Color(0xFFFFD000);
  static const Color jetLagGoldOnContainer = Color(0xFF6F5A00);

  // Tertiary Brand Colors (Purple)
  static const Color jetLagPurple = Color(0xFF70008B);
  static const Color jetLagPurpleContainer = Color(0xFF8E24AA);
  static const Color jetLagPurpleOnContainer = Color(0xFFF7BCFF);

  // Error Colors
  static const Color errorRed = Color(0xFFBA1A1A);
  static const Color errorRedContainer = Color(0xFFFFDAD6);

  // Neutral / Surface Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color neutralGrey = Color(0xFF747878); // outline
  static const Color neutralGreyLight = Color(0xFFC4C7C8); // outlineVariant
  static const Color surfaceLight = Color(0xFFF9F9F9);
  static const Color surfaceDark = Color(0xFF131313);
}
