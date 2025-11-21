import 'package:http/http.dart' as http;
import 'package:jetlag_business_logic/jetlag_business_logic.dart';
import 'utils/safe_json.dart';

class PMPROMembershipService {
  final String baseUrl;
  final String bearerToken;
  PMPROMembershipService({required this.bearerToken, this.baseUrl = wordpressDomain});

  /// Fetch membership level for the currently authenticated user.
  Future<PMPROMemebership?> getMembershipLevel() async {
    final uri = Uri.parse('$baseUrl/wp-json/custom/v1/level');

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $bearerToken',
        'Content-Type': 'application/json'
      },
    );
    if (response.statusCode == 200) {
      final data = safeJsonDecode(
        response.body,
        contentType: response.headers['content-type'],
      );
      var res = PMPROMemebership.fromJson(data);
      return res;
    } else {
      return null;
    }
  }
}
