import 'package:flutter/material.dart';
import 'package:jetlag_widgets/jetlag_widgets.dart';
import 'package:mobile/features/sponsors/domain/entities/sponsor_with_featured_entity.dart';
import 'package:sanitize_html/sanitize_html.dart';

class HorizontalSponsorsCard extends StatelessWidget {
  final SponsorWithFeaturedEntity sponsor;
  final void Function(SponsorWithFeaturedEntity) onTap;

  const HorizontalSponsorsCard({
    super.key,
    required this.sponsor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: () => onTap(sponsor),
      child: Container(
        width: 180,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Hero Image with shadow
            Hero(
              tag: 'sponsor-image-${sponsor.sponsor.id}',
              child: Container(
                width: 180,
                height: 180,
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
                  child: OptimizedNetworkImage(
                    imageUrl: sponsor.featuredImage.guid['rendered'],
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
                ),
              ),
            ),

            // Content below image
            Padding(
              padding:
                  const EdgeInsets.only(left: 4, right: 4, top: 8, bottom: 0),
              child: SizedBox(
                height: 36,
                child: Text(
                  sanitizeHtml(sponsor.sponsor.title.rendered),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
