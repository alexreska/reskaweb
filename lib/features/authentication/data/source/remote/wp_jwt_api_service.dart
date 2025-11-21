import 'package:dio/dio.dart';
import 'package:mobile/core/constants/endpoints.dart';
import 'package:mobile/features/authentication/data/models/wp_jwt_response_model.dart';
import 'package:retrofit/retrofit.dart';

part 'wp_jwt_api_service.g.dart';

class AuthenticateBody {
  final String username;
  final String password;

  AuthenticateBody({
    required this.username,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'password': password,
    };
  }
}

@RestApi(baseUrl: wpJwtApiUrl)
abstract class WpJwtApiService {
  factory WpJwtApiService(Dio dio,
      {String baseUrl, ParseErrorLogger errorLogger}) = _WpJwtApiService;

  @POST('/token')
  Future<HttpResponse<WpJwtSuccessResponseModel>> authenticate(
    @Body() AuthenticateBody body, {
    @DioOptions() Options? options,
  });

  @POST('/token/validate')
  Future<HttpResponse<WpJwtResponseModel>> validateToken(
    @Header('Authorization') String bearerToken, {
    @DioOptions() Options? options,
  });
}
