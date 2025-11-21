import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:sanitize_html/sanitize_html.dart';

/// A SliverPersistentHeader delegate that creates a parallax effect for header images
///
/// This delegate creates an image header with parallax scrolling effect and a title
/// overlay at the bottom of the image. The header collapses to a minimal height
/// when scrolling, while maintaining the parallax effect.
class ParallaxHeaderDelegate extends SliverPersistentHeaderDelegate {
  final String imageUrl;
  final String heroTag;
  final String title;
  final double expandedHeight;

  ParallaxHeaderDelegate({
    required this.imageUrl,
    required this.heroTag,
    required this.title,
    required this.expandedHeight,
  });

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    final double parallaxOffset = shrinkOffset / (maxExtent - minExtent);
    final double opacityValue = 1.0 - (shrinkOffset / maxExtent);

    // Calculate when to completely hide the title (fully scrolled)
    final double titleVisibility =
        1.0 - (shrinkOffset / (maxExtent * 0.7)).clamp(0.0, 1.0);

    return Stack(
      fit: StackFit.expand,
      children: [
        // Parallax effect for the image
        ClipRect(
          child: Opacity(
            opacity: opacityValue.clamp(0.3, 1.0),
            child: Hero(
              tag: heroTag,
              child: Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(imageUrl),
                    fit: BoxFit.cover,
                    alignment: Alignment(0, -0.5 * parallaxOffset),
                  ),
                ),
              ),
            ),
          ),
        ),
        // Gradient overlay - only visible when not fully scrolled
        Positioned.fill(
          child: Opacity(
            opacity: titleVisibility,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withAlpha(105),
                    Colors.black.withAlpha(200),
                  ],
                  stops: const [0.5, 0.8, 1.0],
                ),
              ),
            ),
          ),
        ),
        // Title overlay using HTML - fades out completely when scrolled
        if (titleVisibility > 0)
          Positioned(
            left: 24,
            right: 24,
            bottom: 16,
            child: Opacity(
              opacity: titleVisibility,
              child: Html(
                data: sanitizeHtml(title),
                style: {
                  "body": Style(
                    fontSize: FontSize(24),
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    margin: Margins.zero,
                    padding: HtmlPaddings.zero,
                  ),
                  "p": Style(
                    margin: Margins.zero,
                    padding: HtmlPaddings.zero,
                  ),
                  "a": Style(
                    color: Colors.white,
                    textDecoration: TextDecoration.none,
                  ),
                },
              ),
            ),
          ),
      ],
    );
  }

  @override
  double get maxExtent => expandedHeight;

  @override
  double get minExtent => kToolbarHeight + 30;

  @override
  bool shouldRebuild(covariant ParallaxHeaderDelegate oldDelegate) {
    return oldDelegate.imageUrl != imageUrl ||
        oldDelegate.heroTag != heroTag ||
        oldDelegate.expandedHeight != expandedHeight;
  }
}
