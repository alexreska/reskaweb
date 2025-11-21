import 'package:logger/logger.dart';
import 'package:jetlag_business_logic/jetlag_business_logic.dart';

class UserApp {
  final String bearerToken;
  final WPUser user;

  UserApp({required this.bearerToken, required this.user});

  static Future<UserApp> fromBearer(String bearerToken) async {
    final service = WPUserService(bearerToken: bearerToken);
    WPUser userData;
    try {
      userData = await service.retrieveCurrentUser();
    } catch (error) {
      Logger().e(error);
      throw Exception('Error while retrieving user data');
    }
    return UserApp(
      bearerToken: bearerToken,
      user: userData,
    );
  }
}
