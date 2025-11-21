import 'package:dio/dio.dart';
import 'package:mobile/core/constants/endpoints.dart';
import 'package:mobile/features/posts/data/models/wp_post_model.dart';
import 'package:retrofit/retrofit.dart';

part 'wp_post_api_service.g.dart';

@RestApi(baseUrl: baseUrl)
abstract class WpPostApiService {
  factory WpPostApiService(
    Dio dio, {
    String baseUrl,
    ParseErrorLogger errorLogger,
  }) = _WpPostApiService;

  @GET('/wp/v2/posts')
  Future<HttpResponse<List<WpPostModel>>> getPosts({
    @Query("categories") List<int>? categories,
    @Query("tags") List<int>? tags,
    @DioOptions() Options? options,
  });

  @GET('/wp/v2/posts/{id}')
  Future<HttpResponse<WpPostModel>> getPost(
    @Path("id") int id, {
    @DioOptions() Options? options,
  });
}
