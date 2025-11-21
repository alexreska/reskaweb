import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/sponsors/domain/entities/sponsor_entity.dart';
import 'package:mobile/features/sponsors/domain/entities/sponsor_with_featured_entity.dart';

abstract class SponsorsRepository {
  Future<DataState<List<SponsorEntity>>> getSponsors();
  Future<DataState<List<SponsorWithFeaturedEntity>>>
      getSponsorsWithFeaturedImage();
}
