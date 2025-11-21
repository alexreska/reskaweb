import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:mobile/configs/errors/errors.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/posts/data/sources/remote/wp_post_api_service.dart';
import 'package:mobile/features/posts/domain/entities/wp_post_entity.dart';
import 'package:mobile/features/posts/domain/repositories/wp_post_repository.dart';
import 'package:mobile/injected_container.dart';

class WpPostRepositoryImpl implements WpPostRepository {
  final WpPostApiService wpPostApiService;
  final Logger logger = injector<Logger>();

  WpPostRepositoryImpl({required this.wpPostApiService});

  @override
  Future<DataState<List<WpPostEntity>>> getPosts({
    String? token,
  }) async {
    try {
      final response = await wpPostApiService.getPosts();
      return DataSuccess(response.data);
    } on DioException catch (e) {
      logger.e('DioException: ${e.toString()}');
      logger.e('Error fetching posts: ${e.message}');
      return DataFailed(
        JetLagException('Error fetching posts'),
      );
    }
  }

  @override
  Future<DataState<List<WpPostEntity>>> getPostsByCategory({
    required List<int> categoryIds,
    String? token,
  }) async {
    try {
      final response = await wpPostApiService.getPosts(
        categories: categoryIds,
      );
      return DataSuccess(response.data);
    } on DioException catch (e) {
      logger.e('DioException: ${e.toString()}');
      logger.e('Error fetching posts by category: ${e.message}');
      return DataFailed(
        JetLagException('Error fetching posts by category'),
      );
    }
  }

  @override
  Future<DataState<WpPostEntity>> getPost({
    required int id,
    String? token,
  }) async {
    logger.i('Fetching post with ID: $id');
    try {
      final response = await wpPostApiService.getPost(
        id,
      );
      return DataSuccess(response.data);
    } on DioException catch (e) {
      logger.e('DioException: ${e.toString()}');
      logger.e('Error fetching post: ${e.message}');
      return DataFailed(
        JetLagException('Error fetching post'),
      );
    }
  }
}
