import 'package:dio/dio.dart';
import 'package:mobile/core/constants/endpoints.dart';
import 'package:mobile/features/media/data/models/wp_media_model.dart';
import 'package:retrofit/retrofit.dart';

part 'wp_media_api_service.g.dart';

@RestApi(baseUrl: baseUrl)
abstract class WpMediaApiService {
  factory WpMediaApiService(
    Dio dio, {
    String baseUrl,
    ParseErrorLogger errorLogger,
  }) = _WpMediaApiService;

  @GET('/wp/v2/media')
  Future<HttpResponse<List<WpMediaModel>>> getMediaItems({
    @DioOptions() Options? options,
  });

  @GET('/wp/v2/media/{id}')
  Future<HttpResponse<WpMediaModel>> getMediaItem(
    @Path("id") int id, {
    @DioOptions() Options? options,
  });
}
