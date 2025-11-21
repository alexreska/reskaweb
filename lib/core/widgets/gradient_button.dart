import 'package:flutter/material.dart';

/// A button with gradient background matching the app's design system.
/// 
/// Red gradient (default): #a80000 → #d30000 (top to bottom)
/// Green gradient (WhatsApp): #226214 → #43cc25 (top to bottom)
class GradientButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final List<Color>? gradientColors;
  final bool isLoading;

  const GradientButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.padding,
    this.borderRadius,
    this.gradientColors,
    this.isLoading = false,
  });

  /// Creates a red gradient button (default app style)
  const GradientButton.red({
    super.key,
    required this.onPressed,
    required this.child,
    this.padding,
    this.borderRadius,
    this.isLoading = false,
  }) : gradientColors = const [Color(0xffa80000), Color(0xffd30000)];

  /// Creates a green gradient button (WhatsApp style)
  const GradientButton.whatsapp({
    super.key,
    required this.onPressed,
    required this.child,
    this.padding,
    this.borderRadius,
    this.isLoading = false,
  }) : gradientColors = const [Color(0xff226214), Color(0xff43cc25)];

  @override
  Widget build(BuildContext context) {
    final colors = gradientColors ?? [const Color(0xffa80000), const Color(0xffd30000)];
    final radius = borderRadius ?? BorderRadius.circular(12);
    final buttonPadding = padding ?? const EdgeInsets.symmetric(vertical: 16, horizontal: 24);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: radius,
        boxShadow: onPressed == null
            ? null
            : [
                BoxShadow(
                  color: colors.first.withAlpha(77),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: radius,
          child: Container(
            padding: buttonPadding,
            child: isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : DefaultTextStyle(
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                    child: child,
                  ),
          ),
        ),
      ),
    );
  }
}
