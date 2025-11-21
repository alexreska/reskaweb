import 'package:mobile/features/account/domain/entities/wp_user_response_entity.dart'; // Updated import

abstract class CurrentAccountStates {
  const CurrentAccountStates();
}

class CurrentAccountUnFetched extends CurrentAccountStates {
  const CurrentAccountUnFetched() : super();
}

class CurrentAccountFetched extends CurrentAccountStates {
  final WpUserResponseEntity data;

  CurrentAccountFetched(this.data);
}

class CurrentAccountLoading extends CurrentAccountStates {
  const CurrentAccountLoading() : super();
}

class CurrentAccountError extends CurrentAccountStates {
  final String message;

  CurrentAccountError(this.message);
}
