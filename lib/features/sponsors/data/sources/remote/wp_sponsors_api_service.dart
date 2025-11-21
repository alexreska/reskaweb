import 'package:dio/dio.dart';
import 'package:mobile/core/constants/endpoints.dart';
import 'package:mobile/features/sponsors/data/models/sponsor_model.dart';
import 'package:retrofit/retrofit.dart';

part 'wp_sponsors_api_service.g.dart';

@RestApi(baseUrl: baseUrl)
abstract class WpSponsorsApiService {
  factory WpSponsorsApiService(Dio dio,
      {String baseUrl, ParseErrorLogger errorLogger}) = _WpSponsorsApiService;

  @GET('/wp/v2/sponsors')
  Future<HttpResponse<List<SponsorModel>>> getSponors({
    @DioOptions() Options? options,
    @Header('Authorization') String? bearerToken,
  });
}
