import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:logger/logger.dart';
import 'package:mobile/configs/errors/errors.dart';
import 'package:mobile/core/constants/dio_cache_options.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/media/data/sources/remote/wp_media_api_service.dart';
import 'package:mobile/features/sponsors/data/sources/remote/wp_sponsors_api_service.dart';
import 'package:mobile/features/sponsors/domain/entities/sponsor_entity.dart';
import 'package:mobile/features/sponsors/domain/entities/sponsor_with_featured_entity.dart';
import 'package:mobile/features/sponsors/domain/repositories/sponsors_repository.dart';
import 'package:mobile/injected_container.dart';

class SponsorsRepositoryImpl implements SponsorsRepository {
  final WpSponsorsApiService wpSponsorsApiService;
  final WpMediaApiService wpMediaApiService;
  List<SponsorEntity> cachedSponsors = [];
  List<SponsorWithFeaturedEntity> cachedSponsorsWithFeatured = [];
  SponsorsRepositoryImpl({
    required this.wpSponsorsApiService,
    required this.wpMediaApiService,
  });

  @override
  Future<DataState<List<SponsorEntity>>> getSponsors() async {
    if (cachedSponsors.isNotEmpty) {
      return DataSuccess(cachedSponsors);
    }
    try {
      final response = await wpSponsorsApiService.getSponors(
          options: stateCacheOptions.toOptions());
      injector<Logger>().i(
        'SponsorsRepositoryImpl: Fetched sponsors: ${response.data}',
      );
      if (response.response.statusCode != 200) {
        return DataFailed(
          JetLagException('Failed to fetch sponsors'),
        );
      }
      cachedSponsors = response.data.map((sponsor) => (sponsor)).toList();
      return DataSuccess(cachedSponsors);
    } on DioException catch (e) {
      injector<Logger>().e(
        'SponsorsRepositoryImpl: DioException occurred while fetching sponsors, ${e.message}',
      );
      return DataFailed(
        JetLagException('Error occurred while fetching sponsors'),
      );
    }
  }

  @override
  Future<DataState<List<SponsorWithFeaturedEntity>>>
      getSponsorsWithFeaturedImage() async {
    if (cachedSponsorsWithFeatured.isNotEmpty) {
      return DataSuccess(cachedSponsorsWithFeatured);
    }
    final dataState = await getSponsors();
    List<SponsorWithFeaturedEntity> sponsors = [];
    if (dataState is DataSuccess) {
      for (final sponsor in dataState.data as List<SponsorEntity>) {
        try {
          injector<Logger>().i(
            'SponsorsRepositoryImpl: Fetching featured image (${sponsor.featuredMedia}) for sponsor ${sponsor.id}',
          );
          final response = await wpMediaApiService.getMediaItem(
              sponsor.featuredMedia,
              options: baseCacheOptions.toOptions());
          if (response.response.statusCode == 200) {
            sponsors.add(
              SponsorWithFeaturedEntity(
                sponsor: sponsor,
                featuredImage: response.data,
              ),
            );
          } else {
            return DataFailed(
              JetLagException(
                  'Failed to fetch featured image for sponsor ${sponsor.id}'),
            );
          }
        } on DioException catch (e) {
          injector<Logger>().e(
            'SponsorsRepositoryImpl: DioException occurred while fetching featured image for sponsor ${sponsor.id}\n Error: ${e.message}',
          );
          return DataFailed(
            JetLagException(
                'Error occurred while fetching featured image for sponsor ${sponsor.id}'),
          );
        }
      }

      cachedSponsorsWithFeatured = sponsors;

      return DataSuccess(sponsors);
    } else {
      return DataFailed(
        JetLagException('Error occurred while fetching sponsors'),
      );
    }
  }
}
