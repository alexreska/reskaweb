import 'package:mobile/features/memberships/domain/entities/pmpro_membership_response_entity.dart';

enum MembershipLevel { unAuthenticated, traveler, glamJet, cabinKing, jetQueen }

MembershipLevel getMembershipLevelFromId(
    PmproMembershipResponseEntity? entity) {
  if (entity == null) {
    return MembershipLevel.unAuthenticated;
  }
  switch (entity.id) {
    case "1":
      return MembershipLevel.traveler;
    case "2":
      return MembershipLevel.glamJet;
    case "3":
      return MembershipLevel.cabinKing;
    case "4":
      return MembershipLevel.jetQueen;
    default:
      return MembershipLevel.unAuthenticated;
  }
}
