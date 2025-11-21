import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/memberships/domain/entities/pmpro_membership_response_entity.dart';

abstract class PmproMembershipRepository {
  Future<DataState<PmproMembershipResponseEntity>> getCurrentUserMembership(String token, int userId);
}
