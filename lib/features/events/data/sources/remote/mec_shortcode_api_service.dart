import 'package:dio/dio.dart';
import 'package:mobile/core/constants/endpoints.dart';
import 'package:mobile/features/events/data/models/mec_shortcode_event_model.dart';
import 'package:retrofit/retrofit.dart';

part 'mec_shortcode_api_service.g.dart';

@RestApi(baseUrl: mecApiUrl)
abstract class MecShortcodeApiService {
  factory MecShortcodeApiService(Dio dio,
      {String baseUrl, ParseErrorLogger errorLogger}) = _MecShortcodeApiService;

  @GET('/{code}')
  Future<HttpResponse<List<MECShortCodeEventModel>>> getMecShortcodeEvents(
    @Path('code') String code, {
    @DioOptions() Options? options,
    @Header('Authorization') String? bearerToken,
  });
}
