import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// A performance-optimized network image widget that handles image loading efficiently
/// with proper caching, error handling, and memory management
class OptimizedNetworkImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? errorWidget;
  final Widget? loadingWidget;
  final Duration fadeInDuration;

  const OptimizedNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.errorWidget,
    this.loadingWidget,
    this.fadeInDuration = const Duration(milliseconds: 300),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: fit,
      width: width,
      height: height,
      fadeInDuration: fadeInDuration,
      placeholder: (context, url) =>
          loadingWidget ??
          Container(
            color: theme.colorScheme.surfaceContainer,
            child: const Center(
              child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2)),
            ),
          ),
      errorWidget: (context, url, error) =>
          errorWidget ??
          Container(
            color: theme.colorScheme.surfaceContainer,
            child: Center(
              child: Icon(Icons.broken_image, color: theme.colorScheme.error),
            ),
          ),
    );
  }
}
