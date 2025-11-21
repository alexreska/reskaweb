import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';

class ContentCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final Widget? subtitle;
  final Widget? badge;
  final VoidCallback? onTap;
  final double width;
  final double imageHeight;
  final EdgeInsetsGeometry contentPadding;

  const ContentCard({
    super.key,
    required this.imageUrl,
    required this.title,
    this.subtitle,
    this.badge,
    this.onTap,
    this.width = 180,
    this.imageHeight = 180,
    this.contentPadding =
        const EdgeInsets.only(left: 4, right: 4, top: 8, bottom: 0),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Image with optional badge
            Container(
              width: width,
              height: imageHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: theme.colorScheme.shadow.withAlpha(26),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Stack(
                  children: [
                    // Background image
                    OptimizedNetworkImage(
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      errorWidget: Container(
                        color: theme.colorScheme.surfaceContainer,
                        child: Center(
                          child: Icon(
                            Icons.broken_image,
                            color: theme.colorScheme.error,
                          ),
                        ),
                      ),
                      loadingWidget: Container(
                        color: theme.colorScheme.surfaceContainer,
                        child: const Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                      fadeInDuration: const Duration(milliseconds: 300),
                    ),

                    // Optional badge
                    if (badge != null)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: badge!,
                      ),
                  ],
                ),
              ),
            ),

            // Content below image
            Padding(
              padding: contentPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Optional subtitle
                  if (subtitle != null) ...[
                    SizedBox(
                      child: subtitle!,
                    ),
                    const SizedBox(height: 4),
                  ],

                  // Title
                  Html(
                    data: title,
                    style: {
                      "body": Style(
                        fontSize: FontSize(20),
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                        margin: Margins.zero,
                        padding: HtmlPaddings.zero,
                        maxLines: 2,
                        textOverflow: TextOverflow.ellipsis,
                      ),
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
