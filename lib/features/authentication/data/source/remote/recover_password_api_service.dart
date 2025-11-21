import 'package:dio/dio.dart';
import 'package:mobile/core/constants/endpoints.dart';
import 'package:retrofit/retrofit.dart';

part 'recover_password_api_service.g.dart';

class Response {
  final String message;

  Response({required this.message});

  factory Response.fromJson(Map<String, dynamic> json) {
    return Response(
      message: json['message'] as String,
    );
  }
}

class RequestPasswordBody {
  final String login;
  final String key;
  final String password;

  RequestPasswordBody({
    required this.login,
    required this.key,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'login': login,
      'key': key,
      'password': password,
    };
  }
}

@RestApi(baseUrl: wpRecoverPaswordApiUrl)
abstract class WpRecoverPasswordApiService {
  factory WpRecoverPasswordApiService(Dio dio,
      {String baseUrl,
      ParseErrorLogger errorLogger}) = _WpRecoverPasswordApiService;

  @POST('/forgot-password')
  Future<HttpResponse<Response>> requestPasswordChange(
    @Query('email') String email, {
    @DioOptions() Options? options,
  });

  @GET('/validate-key')
  Future<HttpResponse<Response>> validateKey(
    @Query('login') String login,
    @Query('key') String key, {
    @DioOptions() Options? options,
  });

  @POST('/reset-password')
  Future<HttpResponse<Response>> changePassword(
    @Body() RequestPasswordBody requestPasswordBody, {
    @DioOptions() Options? options,
  });
}
