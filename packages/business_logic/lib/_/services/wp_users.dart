import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:jetlag_business_logic/jetlag_business_logic.dart';
import 'utils/safe_json.dart';

class WPUserService {
  final String baseUrl;
  final String? bearerToken;

  WPUserService({
    this.bearerToken,
    this.baseUrl = wordpressDomain,
  });

  Map<String, String> get _authHeader {
    if (bearerToken == null) {
      return {};
    }
    return {'Authorization': 'Bearer $bearerToken'};
  }

  Future<List<WPUser>> listUsers({
    String context = 'view',
    int page = 1,
    int perPage = 10,
    String? search,
    List<int>? exclude,
    List<int>? include,
    int? offset,
    String order = 'asc',
    String orderby = 'name',
    List<String>? slug,
    List<String>? roles,
    List<String>? capabilities,
    String? who,
    bool? hasPublishedPosts,
  }) async {
    final url =
        Uri.parse('$baseUrl/wp-json/wp/v2/users').replace(queryParameters: {
      'context': context,
      'page': page.toString(),
      'per_page': perPage.toString(),
      if (search != null) 'search': search,
      if (exclude != null) 'exclude': exclude.join(','),
      if (include != null) 'include': include.join(','),
      if (offset != null) 'offset': offset.toString(),
      'order': order,
      'orderby': orderby,
      if (slug != null) 'slug': slug.join(','),
      if (roles != null) 'roles': roles.join(','),
      if (capabilities != null) 'capabilities': capabilities.join(','),
      if (who != null) 'who': who,
      if (hasPublishedPosts != null)
        'has_published_posts': hasPublishedPosts.toString(),
    });

    final response = await http.get(url, headers: _authHeader);

    if (response.statusCode == 200) {
      final List<dynamic> body = safeJsonDecode(
        response.body,
        contentType: response.headers['content-type'],
      ) as List<dynamic>;
      return body.map((json) => WPUser.fromJson(json)).toList();
    } else {
      throw WPUserException(
          'Failed to list users: ${response.statusCode} ${response.body}');
    }
  }

  Future<WPUser> createUser({
    required String username,
    String? name,
    String? firstName,
    String? lastName,
    required String email,
    String? url,
    String? description,
    String? locale,
    String? nickname,
    String? slug,
    List<String>? roles,
    required String password,
    Map<String, dynamic>? meta,
  }) async {
    final url = Uri.parse('$baseUrl/wp-json/wp/v2/users');
    final response = await http.post(
      url,
      headers: {
        ...{'Content-Type': 'application/json'},
        ..._authHeader
      },
      body: jsonEncode({
        'username': username,
        if (name != null) 'name': name,
        if (firstName != null) 'first_name': firstName,
        if (lastName != null) 'last_name': lastName,
        'email': email,
        'url': url,
        if (description != null) 'description': description,
        if (locale != null) 'locale': locale,
        if (nickname != null) 'nickname': nickname,
        if (slug != null) 'slug': slug,
        if (roles != null) 'roles': roles,
        'password': password,
        if (meta != null) 'meta': meta,
      }),
    );

    if (response.statusCode == 201) {
      return WPUser.fromJson(safeJsonDecode(
        response.body,
        contentType: response.headers['content-type'],
      ));
    } else {
      throw WPUserException(
          'Failed to create user: ${response.statusCode} ${response.body}');
    }
  }

  Future<WPUser> retrieveUser(int id, {String context = 'view'}) async {
    final url =
        Uri.parse('$baseUrl/wp-json/wp/v2/users/$id').replace(queryParameters: {
      'context': context,
    });

    final response = await http.get(url, headers: _authHeader);

    if (response.statusCode == 200) {
      return WPUser.fromJson(safeJsonDecode(
        response.body,
        contentType: response.headers['content-type'],
      ));
    } else {
      throw WPUserException(
          'Failed to retrieve user: ${response.statusCode} ${response.body}');
    }
  }

  Future<WPUser> updateUser(
    int id, {
    String? username,
    String? name,
    String? firstName,
    String? lastName,
    String? email,
    String? url,
    String? description,
    String? locale,
    String? nickname,
    String? slug,
    List<String>? roles,
    String? password,
    Map<String, dynamic>? meta,
  }) async {
    final url = Uri.parse('$baseUrl/wp-json/wp/v2/users/$id');
    final response = await http.post(
      url,
      headers: {
        ...{'Content-Type': 'application/json'},
        ..._authHeader
      },
      body: jsonEncode({
        if (username != null) 'username': username,
        if (name != null) 'name': name,
        if (firstName != null) 'first_name': firstName,
        if (lastName != null) 'last_name': lastName,
        if (email != null) 'email': email,
        'url': url,
        if (description != null) 'description': description,
        if (locale != null) 'locale': locale,
        if (nickname != null) 'nickname': nickname,
        if (slug != null) 'slug': slug,
        if (roles != null) 'roles': roles,
        if (password != null) 'password': password,
        if (meta != null) 'meta': meta,
      }),
    );

    if (response.statusCode == 200) {
      return WPUser.fromJson(safeJsonDecode(
        response.body,
        contentType: response.headers['content-type'],
      ));
    } else {
      throw WPUserException(
          'Failed to update user: ${response.statusCode} ${response.body}');
    }
  }

  Future<void> deleteUser(int id, {required int reassign}) async {
    final url =
        Uri.parse('$baseUrl/wp-json/wp/v2/users/$id').replace(queryParameters: {
      'force': 'true',
      'reassign': reassign.toString(),
    });

    final response = await http.delete(url, headers: _authHeader);

    if (response.statusCode != 200) {
      throw WPUserException(
          'Failed to delete user: ${response.statusCode} ${response.body}');
    }
  }

  Future<WPUser> retrieveCurrentUser({String context = 'view'}) async {
    final url =
        Uri.parse('$baseUrl/wp-json/wp/v2/users/me').replace(queryParameters: {
      'context': context,
    });

    final response = await http.post(url, headers: _authHeader);

    if (response.statusCode == 200) {
      Logger().d('response.body: ${response.body}');
      return WPUser.fromJson(safeJsonDecode(
        response.body,
        contentType: response.headers['content-type'],
      ));
    } else {
      throw WPUserException(
          'Failed to retrieve current user: ${response.statusCode} ${response.body}');
    }
  }

  Future<WPUser> updateCurrentUser({
    String? username,
    String? name,
    String? firstName,
    String? lastName,
    String? email,
    String? url,
    String? description,
    String? locale,
    String? nickname,
    String? slug,
    List<String>? roles,
    String? password,
    Map<String, dynamic>? meta,
  }) async {
    final url = Uri.parse('$baseUrl/wp-json/wp/v2/users/me');
    final response = await http.post(
      url,
      headers: {
        ...{'Content-Type': 'application/json'},
        ..._authHeader
      },
      body: jsonEncode({
        if (username != null) 'username': username,
        if (name != null) 'name': name,
        if (firstName != null) 'first_name': firstName,
        if (lastName != null) 'last_name': lastName,
        if (email != null) 'email': email,
        'url': url,
        if (description != null) 'description': description,
        if (locale != null) 'locale': locale,
        if (nickname != null) 'nickname': nickname,
        if (slug != null) 'slug': slug,
        if (roles != null) 'roles': roles,
        if (password != null) 'password': password,
        if (meta != null) 'meta': meta,
      }),
    );

    if (response.statusCode == 200) {
      return WPUser.fromJson(safeJsonDecode(
        response.body,
        contentType: response.headers['content-type'],
      ));
    } else {
      throw WPUserException(
          'Failed to update current user: ${response.statusCode} ${response.body}');
    }
  }

  Future<void> deleteCurrentUser({required int reassign}) async {
    final url =
        Uri.parse('$baseUrl/wp-json/wp/v2/users/me').replace(queryParameters: {
      'force': 'true',
      'reassign': reassign.toString(),
    });

    final response = await http.delete(url, headers: _authHeader);

    if (response.statusCode != 200) {
      throw WPUserException(
          'Failed to delete current user: ${response.statusCode} ${response.body}');
    }
  }
}

class WPUserException implements Exception {
  final String message;

  WPUserException(this.message);

  @override
  String toString() {
    return 'WPUserException: $message';
  }
}
