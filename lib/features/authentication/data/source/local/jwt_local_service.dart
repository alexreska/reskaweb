import 'package:mobile/core/constants/secure_storage.dart';
import 'package:mobile/core/resources/secure_storage.dart';

class JwtLocalService {
  final SecureStorage secureStorage;

  JwtLocalService({required this.secureStorage});

  Future<String> getToken() async {
    final result = await secureStorage.read(key: bearerTokenName);
    // Return empty string instead of throwing; callers can interpret empty
    return result ?? '';
  }

  Future<void> saveToken(String token) async {
    await secureStorage.write(key: bearerTokenName, value: token);
  }

  Future<void> deleteToken() async {
    await secureStorage.delete(key: bearerTokenName);
  }
}
