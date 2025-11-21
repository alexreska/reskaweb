import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/media/domain/entities/wp_media_entity.dart';

abstract class WpMediaRepository {
  /// Get all media items
  Future<DataState<List<WpMediaEntity>>> getMediaItems({
    String? token,
    List<int>? categories,
    List<int>? tags,
  });

  /// Get a single media item by ID
  Future<DataState<WpMediaEntity>> getMediaItem({
    required int id,
    String? token,
  });
}
