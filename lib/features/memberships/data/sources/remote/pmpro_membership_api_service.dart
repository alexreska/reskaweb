import 'package:dio/dio.dart';
import 'package:mobile/core/constants/endpoints.dart';
import 'package:mobile/features/memberships/data/models/pmpro_membership_response_model.dart';
import 'package:retrofit/retrofit.dart';

part 'pmpro_membership_api_service.g.dart';

@RestApi(baseUrl: membershipLevelApiUrl)
abstract class PmproMembershipApiService {
  factory PmproMembershipApiService(
    Dio dio, {
    String baseUrl,
    ParseErrorLogger errorLogger,
  }) = _PmproMembershipApiService;

  @GET('/level')
  Future<HttpResponse<dynamic>> getMembershipLevelForUser({
    @DioOptions() Options? options,
  });

  @GET('/levels')
  Future<HttpResponse<Map<String, PmproMembershipResponseModel>>>
      getMembershipLevelsForUser({
    @DioOptions() Options? options,
  });
}
