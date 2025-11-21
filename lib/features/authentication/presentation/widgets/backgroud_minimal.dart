import 'package:flutter/material.dart';

class MinimalWaveBackground extends StatelessWidget {
  final Widget child;
  final bool enableScroll;
  final Widget? logo;
  final String title;
  final String subtitle;
  
  const MinimalWaveBackground({
    super.key,
    required this.child,
    this.enableScroll = true,
    this.logo,
    this.title = '',
    this.subtitle = '',
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final safeAreaTop = MediaQuery.of(context).padding.top;
    final safeAreaBottom = MediaQuery.of(context).padding.bottom;
    
    // Calculate header height based on content
    final hasHeader = logo != null || title.isNotEmpty || subtitle.isNotEmpty;
    final headerHeight = hasHeader ? screenHeight * 0.35 : 0.0;
    
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Fixed background with wave
          Positioned.fill(
            child: CustomPaint(
              painter: MinimalWavePainter(
                headerHeight: headerHeight + safeAreaTop,
              ),
            ),
          ),
          
          // Content area
          Column(
            children: [
              // Header section (black background with logo, title, subtitle)
              if (hasHeader) ...[
                Container(
                  height: headerHeight + safeAreaTop,
                  padding: EdgeInsets.only(
                    top: safeAreaTop + 16,
                    left: 24,
                    right: 24,
                    bottom: 24,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (logo != null) ...[
                        logo!,
                        const SizedBox(height: 16),
                      ],
                      if (title.isNotEmpty) ...[
                        Text(
                          title,
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                      ],
                      if (subtitle.isNotEmpty)
                        Text(
                          subtitle,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.white70,
                          ),
                          textAlign: TextAlign.center,
                          softWrap: true,
                        ),
                    ],
                  ),
                ),
              ],
              
              // Form content section (white background)
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.only(
                    bottom: enableScroll ? safeAreaBottom : 0,
                  ),
                  child: enableScroll
                      ? SingleChildScrollView(
                          padding: EdgeInsets.only(
                            left: 24,
                            right: 24,
                            top: 32,
                            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                          ),
                          physics: const ClampingScrollPhysics(),
                          child: child,
                        )
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                          child: child,
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class MinimalWavePainter extends CustomPainter {
  final double headerHeight;

  MinimalWavePainter({required this.headerHeight});

  @override
  void paint(Canvas canvas, Size size) {
    final backgroundColor = Colors.black;
    final waveColor = Colors.white;

    // Fill top background (black)
    Paint backgroundPaint = Paint()..color = backgroundColor;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, headerHeight),
      backgroundPaint,
    );

    // Draw wave transition
    Path path = Path();
    Paint wavePaint = Paint()
      ..color = waveColor
      ..style = PaintingStyle.fill;

    final waveHeight = size.height * 0.03; // Subtle wave height
    
    // Start from the bottom of header
    path.moveTo(0, headerHeight);
    
    // Create smooth wave curve
    path.cubicTo(
      size.width * 0.25, headerHeight + waveHeight,
      size.width * 0.75, headerHeight - waveHeight,
      size.width, headerHeight,
    );
    
    // Complete the white background area
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, wavePaint);
  }

  @override
  bool shouldRepaint(covariant MinimalWavePainter oldDelegate) {
    return oldDelegate.headerHeight != headerHeight;
  }
}
