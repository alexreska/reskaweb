import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:jetlag_business_logic/jetlag_business_logic.dart';
import 'utils/safe_json.dart';

class WPJWTAuthService {
  final String baseUrl;

  WPJWTAuthService({
    this.baseUrl = wordpressDomain,
  });

  Future<AuthData> authenticateUser(String username, String password) async {
    final url = Uri.parse('$baseUrl/wp-json/jwt-auth/v1/token');
    final response = await http.post(
      url,
      body: {'username': username, 'password': password},
    );

    final responseBody = safeJsonDecode(
      response.body,
      contentType: response.headers['content-type'],
    );
    Logger().t('StatusCode: ${response.statusCode}');
    Logger().t(responseBody);
    if (response.statusCode == 200) {
      final response = AuthData.fromJson(responseBody);
      Logger().i(response);
      return response;
    } else {
      throw Exception(
          'Failed to authenticate: ${responseBody['message'] ?? response.body}');
    }
  }

  Future<AuthResponse> validateToken(String token) async {
    final url = Uri.parse('$baseUrl/wp-json/jwt-auth/v1/token/validate');
    final response = await http.post(
      url,
      headers: {'Authorization': 'Bearer $token'},
    );

    final responseBody = safeJsonDecode(
      response.body,
      contentType: response.headers['content-type'],
    );

    if (response.statusCode == 200) {
      final response = AuthResponse.fromJson(responseBody);
      Logger().i(response);
      return response;
    } else {
      throw Exception(
          'Failed to validate token: ${responseBody['message'] ?? response.body}');
    }
  }

  Future<AuthResponse> renewToken(String token) async {
    final url = Uri.parse('$baseUrl/wp-json/jwt-auth/v1/token/refresh');
    final response = await http.post(
      url,
    );

    final responseBody = safeJsonDecode(
      response.body,
      contentType: response.headers['content-type'],
    );

    if (response.statusCode == 200) {
      return AuthResponse.fromJson(responseBody);
    } else {
      throw Exception(
          'Failed to refresh token: ${responseBody['message'] ?? response.body}');
    }
  }
}
