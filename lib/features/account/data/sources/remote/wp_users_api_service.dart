import 'package:dio/dio.dart';
import 'package:mobile/core/constants/endpoints.dart';
import 'package:mobile/features/account/data/models/wp_user_response_model.dart';
import 'package:retrofit/retrofit.dart';

part 'wp_users_api_service.g.dart';

class CreateWpUserBody {
  CreateWpUserBody({
    required this.username,
    this.name,
    this.firstName,
    this.lastName,
    required this.email,
    this.url,
    this.description,
    this.locale,
    this.nickname,
    this.slug,
    this.roles,
    required this.password,
    this.meta,
  });

  final String username;
  final String? name;
  final String? firstName;
  final String? lastName;
  final String email;
  final String? url;
  final String? description;
  final String? locale;
  final String? nickname;
  final String? slug;
  final List<String>? roles;
  final String password;
  final Map<String, dynamic>? meta;

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      if (name != null) 'name': name,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      'email': email,
      if (url != null) 'url': url,
      if (description != null) 'description': description,
      if (locale != null) 'locale': locale,
      if (nickname != null) 'nickname': nickname,
      if (slug != null) 'slug': slug,
      if (roles != null) 'roles': roles,
      'password': password,
      if (meta != null) 'meta': meta,
    };
  }
}

class UpdateWpUserBody {
  UpdateWpUserBody({
    this.username,
    this.name,
    this.firstName,
    this.lastName,
    this.email,
    this.url,
    this.description,
    this.locale,
    this.nickname,
    this.slug,
    this.roles,
    this.meta,
    this.password,
  });

  final String? username;
  final String? name;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? url;
  final String? description;
  final String? locale;
  final String? nickname;
  final String? slug;
  final List<String>? roles;
  final String? password;
  final Map<String, dynamic>? meta;

  Map<String, dynamic> toJson() {
    return {
      if (username != null) 'username': username,
      if (name != null) 'name': name,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (email != null) 'email': email,
      if (url != null) 'url': url,
      if (description != null) 'description': description,
      if (locale != null) 'locale': locale,
      if (nickname != null) 'nickname': nickname,
      if (slug != null) 'slug': slug,
      if (roles != null) 'roles': roles,
      if (meta != null) 'meta': meta,
      if (password != null) 'password': password,
    };
  }
}

@RestApi(baseUrl: wpUsersApiUrl)
abstract class WpUsersApiService {
  factory WpUsersApiService(
    Dio dio, {
    String baseUrl,
    ParseErrorLogger errorLogger,
  }) = _WpUsersApiService;

  @POST('/me')
  Future<HttpResponse<WpUserResponseModel>> getMe({
    @DioOptions() Options? options,
    @Query('context') String context = 'view',
  });

  @GET('/{id}')
  Future<HttpResponse<WpUserResponseModel>> getUserById(
    @Path('id') int id, {
    @DioOptions() Options? options,
  });

  @GET('/')
  Future<HttpResponse<List<WpUserResponseModel>>> getUsers({
    @DioOptions() Options? options,
    @Query('context') String context = 'view',
    @Query('page') int page = 1,
    @Query('perPage') int perPage = 10,
    @Query('search') String? search,
    @Query('exclude') List<int>? exclude,
    @Query('include') List<int>? include,
    @Query('offset') int? offset,
    @Query('order') String order = 'asc',
    @Query('orderby') String orderby = 'name',
    @Query('slug') List<String>? slug,
    @Query('roles') List<String>? roles,
    @Query('capabilities') List<String>? capabilities,
    @Query('who') String? who,
    @Query('hasPublishedPosts') bool? hasPublishedPosts,
  });

  @POST('/')
  Future<HttpResponse<WpUserResponseModel>> createUser(
    @Body() CreateWpUserBody body, {
    @DioOptions() Options? options,
  });

  @PUT('/{id}')
  Future<HttpResponse<WpUserResponseModel>> updateUser(
    @Path('id') int id,
    @Body() CreateWpUserBody body, {
    @DioOptions() Options? options,
  });

  @DELETE('/{id}')
  Future<HttpResponse<WpUserResponseModel>> deleteUser(
    @Path('id') int id, {
    @Query('force') bool force = false,
    @Query('reassign') int? reassign,
    @DioOptions() Options? options,
  });

  @PUT('/me')
  Future<HttpResponse<WpUserResponseModel>> updateMe(
    @Body() UpdateWpUserBody body, {
    @DioOptions() Options? options,
  });

  @DELETE('/me')
  Future<HttpResponse<void>> deleteMe({
    @Query('force') bool force = false,
    @Query('reassign') int? reassign,
    @DioOptions() Options? options,
  });
}
