import 'package:mobile/features/memberships/domain/entities/pmpro_membership_response_entity.dart';

abstract class CurrentMembershipStates {}

class CurrentMembershipUnFetched extends CurrentMembershipStates {}

class CurrentMembershipFetched extends CurrentMembershipStates {
  final PmproMembershipResponseEntity data;

  CurrentMembershipFetched(this.data);  
}

class CurrentMembershipLoading extends CurrentMembershipStates {}

class CurrentMembershipError extends CurrentMembershipStates {
  final String message;

  CurrentMembershipError(this.message);
}
