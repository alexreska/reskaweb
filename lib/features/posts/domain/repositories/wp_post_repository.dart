import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/posts/domain/entities/wp_post_entity.dart';

abstract class WpPostRepository {
  /// Get all posts
  Future<DataState<List<WpPostEntity>>> getPosts({
    String? token,
  });

  /// Get posts by category
  Future<DataState<List<WpPostEntity>>> getPostsByCategory({
    required List<int> categoryIds,
    String? token,
  });

  /// Get a single post by ID
  Future<DataState<WpPostEntity>> getPost({
    required int id,
    String? token,
  });
}
