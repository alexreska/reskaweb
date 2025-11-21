import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:mobile/configs/errors/errors.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/media/data/sources/remote/wp_media_api_service.dart';
import 'package:mobile/features/media/domain/entities/wp_media_entity.dart';
import 'package:mobile/features/media/domain/repositories/wp_media_repository.dart';
import 'package:mobile/injected_container.dart';

class WpMediaRepositoryImpl implements WpMediaRepository {
  final WpMediaApiService wpMediaApiService;
  final Logger logger = injector<Logger>();

  WpMediaRepositoryImpl({required this.wpMediaApiService});

  @override
  Future<DataState<List<WpMediaEntity>>> getMediaItems({
    String? token,
    List<int>? categories,
    List<int>? tags,
  }) async {
    logger.i('Fetching media items with categories: $categories, tags: $tags');
    try {
      final response = await wpMediaApiService.getMediaItems();
      return DataSuccess(response.data);
    } on DioException catch (e) {
      logger.e('DioException: ${e.toString()}');
      logger.e('Error fetching media items: ${e.message}');
      return DataFailed(
        JetLagException('Error fetching media items'),
      );
    }
  }

  @override
  Future<DataState<WpMediaEntity>> getMediaItem({
    required int id,
    String? token,
  }) async {
    logger.i('Fetching media item with ID: $id');
    try {
      final response = await wpMediaApiService.getMediaItem(
        id,
      );
      return DataSuccess(response.data);
    } on DioException catch (e) {
      logger.e('DioException: ${e.toString()}');
      logger.e('Error fetching media item: ${e.message}');
      return DataFailed(
        JetLagException('Error fetching media item'),
      );
    }
  }
}
