import 'package:equatable/equatable.dart';

class WpJwtResponseEntity extends Equatable {
  final String code;
  final WpJwtResponseDataEntity data;
  final String? message;

  const WpJwtResponseEntity({
    required this.code,
    required this.data,
    this.message,
  });

  @override
  List<Object?> get props => [code, data, message];
}

class WpJwtResponseDataEntity extends Equatable {
  final int status;

  const WpJwtResponseDataEntity({
    required this.status,
  });

  @override
  List<Object?> get props => [status];
}

class WpJwtSuccessResponseEntity extends Equatable {
  final String token;
  final String email;
  final String nicename;
  final String displayName;

  const WpJwtSuccessResponseEntity({
    required this.token,
    required this.email,
    required this.nicename,
    required this.displayName,
  });

  @override
  List<Object?> get props => [
        token,
        email,
        nicename,
        displayName,
      ];
}
