import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:jetlag_business_logic/_/utilities/constants.dart';

class WpRecoverPaswordService {
  final String baseUrl;
  final http.Client _client;

  WpRecoverPaswordService({
    this.baseUrl = wordpressDomain,
    http.Client? client,
  }) : _client = client ?? http.Client();

  /// Request password change for the given email
  Future<bool> requestPasswordChange(String email) async {
    final url = Uri.parse(
        '$baseUrl/wp-json/custom/v1/account/forgot-password/?email=$email');
    final response = await _client.post(url);

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception(
          'Failed to request password change: ${response.statusCode}');
    }
  }

  /// Validate account reset password key
  Future<bool> validateKey({required String login, required String key}) async {
    final url = Uri.parse(
        '$baseUrl/wp-json/custom/v1/account/validate-key/?login=$login&key=$key');
    final response = await _client.get(url);

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to validate key: ${response.statusCode}');
    }
  }

  /// Change password with provided key
  Future<bool> changePassword({
    required String login,
    required String key,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/wp-json/custom/v1/account/reset-password');
    final response = await _client.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'login': login,
        'key': key,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception('Failed to change password: ${response.statusCode}');
    }
  }

  void dispose() {
    _client.close();
  }
}
