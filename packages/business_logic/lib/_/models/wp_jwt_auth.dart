class AuthResponse {
  final bool success;
  final AuthData? data;
  final String? message;

  AuthResponse({required this.success, this.data, this.message});

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      success: json['success'] as bool,
      data: json['data'] != null ? AuthData.fromJson(json['data']) : null,
      message: json['message'] as String?,
    );
  }
}

class AuthData {
  final String? token;
  final String? email;
  final String? nicename;
  final String? firstName;
  final String? lastName;
  final String? displayName;

  AuthData({
    this.token,
    this.email,
    this.nicename,
    this.firstName,
    this.lastName,
    this.displayName,
  });

  factory AuthData.fromJson(Map<String, dynamic> json) {
    return AuthData(
      token: json['token'] as String?,
      email: json['user_email'] as String?,
      nicename: json['user_nicename'] as String?,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      displayName: json['display_name'] as String?,
    );
  }
}
