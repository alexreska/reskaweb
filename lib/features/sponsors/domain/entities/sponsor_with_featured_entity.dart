import 'package:mobile/features/media/domain/entities/wp_media_entity.dart';
import 'package:mobile/features/sponsors/domain/entities/sponsor_entity.dart';

class SponsorWithFeaturedEntity {
  final SponsorEntity sponsor;
  final WpMediaEntity featuredImage;

  SponsorWithFeaturedEntity({
    required this.sponsor,
    required this.featuredImage,
  });
}
