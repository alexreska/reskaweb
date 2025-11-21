import 'dart:ui';

/// The primitive color palette for the JetLag application.
///
/// This class defines the core brand and semantic colors.
/// Use [Theme.of(context).colorScheme] for UI implementation where possible.
class Palette {
  const Palette._();

  // Brand Primitives
  static const Color jetLagRed = Color(0xFFD30000);
  static const Color jetLagRedDark = Color(0xFFA80000);
  static const Color jetLagBlack = Color(0xFF000000);
  static const Color jetLagWhite = Color(0xFFFFFFFF);

  // Semantic Colors (Scanner/WhatsApp)
  static const Color laserGreen = Color(0xFF00FF00);
  static const Color scanOrange = Color(0xFFFFA500);
  static const Color whatsappGreenLight = Color(0xFF25D366);
  static const Color whatsappGreenDark = Color(0xFF075E54);

  // Neutral Colors
  static const Color neutralGrey = Color(0xFF747878);
  static const Color neutralGreyLight = Color(0xFFC4C7C8);
}
