import 'package:flutter/material.dart';

class HomeSection extends StatelessWidget {
  final String title;
  final String subTitle;
  final Widget child;
  final double bottomSizeHeight;
  final List<int>?
  redWordIndices; // 0-based indices of words to render in red gradient

  const HomeSection({
    super.key,
    required this.title,
    this.subTitle = '',
    required this.child,
    this.bottomSizeHeight = 32,
    this.redWordIndices,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        // Stylized section header (matches provided design):
        // - Black bar background
        // - First word highlighted (primary color) and rest in onSurface
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            // Keep padding for the title but remove the black background so the
            // header is transparent and overlays the parent background.
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              child: _buildStyledTitle(context, theme),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (subTitle.isNotEmpty)
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  subTitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withAlpha(150),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        child,
        SizedBox(height: bottomSizeHeight),
      ],
    );
  }

  // Build a styled title where specified words use a red gradient and others use onSurface color.
  // If redWordIndices is null or empty, defaults to just the first word in red.
  Widget _buildStyledTitle(BuildContext context, ThemeData theme) {
    final parts = title.split(RegExp(r"\s+"));
    if (parts.isEmpty) return const SizedBox.shrink();

    // Determine which word indices should be red (default: just index 0)
    final Set<int> redIndices =
        redWordIndices != null && redWordIndices!.isNotEmpty
        ? redWordIndices!.toSet()
        : {0};

    final TextStyle base =
        theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          letterSpacing: 1.6,
        ) ??
        const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.6);

    // Create a red gradient from darker red to official red (brand book)
    // Gradient: #a80000 → #d30000 (top to bottom)
    const gradient = LinearGradient(
      colors: [Color(0xffa80000), Color(0xffd30000)],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );

    // Build a list of styled text widgets for each word
    return LayoutBuilder(
      builder: (context, constraints) {
        final List<Widget> wordWidgets = [];

        for (int i = 0; i < parts.length; i++) {
          final word = parts[i].toUpperCase();
          final isRed = redIndices.contains(i);

          if (isRed) {
            // Measure this word for the shader
            final textPainter = TextPainter(
              text: TextSpan(text: word, style: base),
              textDirection: Directionality.of(context),
            )..layout();

            final shaderRect = Rect.fromLTWH(
              0,
              0,
              textPainter.width == 0 ? 200 : textPainter.width,
              textPainter.height == 0
                  ? base.fontSize ?? 24
                  : textPainter.height,
            );
            final shader = gradient.createShader(shaderRect);
            final Paint paint = Paint()..shader = shader;
            final TextStyle gradientStyle = base.copyWith(foreground: paint);

            wordWidgets.add(Text(word, style: gradientStyle));
          } else {
            // White text
            final restStyle = base.copyWith(color: theme.colorScheme.onSurface);
            wordWidgets.add(Text(word, style: restStyle));
          }

          // Add space after each word except the last
          if (i < parts.length - 1) {
            wordWidgets.add(Text(' ', style: base));
          }
        }

        return Wrap(
          alignment: WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 0,
          runSpacing: 0,
          children: wordWidgets,
        );
      },
    );
  }
}
