import 'package:mobile/features/authentication/domain/entities/wp_jwt_response_entity.dart';

class WpJwtResponseModel extends WpJwtResponseEntity {
  const WpJwtResponseModel({
    required super.code,
    required super.data,
    super.message,
  });

  factory WpJwtResponseModel.fromJson(Map<String, dynamic> json) {
    return WpJwtResponseModel(
      code: json['code'],
      data: WpJwtResponseDataModel.fromJson(json['data']),
      message: json['message'],
    );
  }
}

class WpJwtResponseDataModel extends WpJwtResponseDataEntity {
  const WpJwtResponseDataModel({
    required super.status,
  });

  factory WpJwtResponseDataModel.fromJson(Map<String, dynamic> json) {
    return WpJwtResponseDataModel(
      status: json['status'],
    );
  }
}

class WpJwtSuccessResponseModel extends WpJwtSuccessResponseEntity {
  const WpJwtSuccessResponseModel({
    required super.token,
    required super.email,
    required super.nicename,
    required super.displayName,
  });

  factory WpJwtSuccessResponseModel.fromJson(Map<String, dynamic> json) {
    return WpJwtSuccessResponseModel(
      token: json['token'],
      email: json['user_email'],
      nicename: json['user_nicename'],
      displayName: json['user_display_name'],
    );
  }
}
