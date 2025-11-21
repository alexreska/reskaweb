import 'package:mobile/features/memberships/domain/entities/pmpro_membership_response_entity.dart';

class PmproMembershipResponseModel extends PmproMembershipResponseEntity {
  const PmproMembershipResponseModel({
    required super.id,
    required super.subscriptionId,
    required super.name,
    required super.description,
    required super.confirmation,
    required super.expirationNumber,
    required super.expirationPeriod,
    required super.allowSignups,
    required super.initialPayment,
    required super.billingAmount,
    required super.cycleNumber,
    required super.cyclePeriod,
    required super.billingLimit,
    required super.trialAmount,
    required super.trialLimit,
    required super.codeId,
    required super.startDate,
    super.endDate,
    required super.categories,
  });

  factory PmproMembershipResponseModel.fromJson(Map<String, dynamic> json) {
    return PmproMembershipResponseModel(
      id: json['ID'] as String,
      subscriptionId: json['subscription_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      confirmation: json['confirmation'] as String,
      expirationNumber: json['expiration_number'] as String,
      expirationPeriod: json['expiration_period'] as String,
      allowSignups: json['allow_signups'] as String,
      initialPayment: json['initial_payment'].toDouble(),
      billingAmount: json['billing_amount'].toDouble(),
      cycleNumber: json['cycle_number'] as String,
      cyclePeriod: json['cycle_period'] as String,
      billingLimit: json['billing_limit'] as String,
      trialAmount: json['trial_amount'].toDouble(),
      trialLimit: json['trial_limit'] as String,
      codeId: json['code_id'] as String,
      startDate: json['startdate'] as String,
      endDate: json['enddate'] as String?,
      categories: json['categories'] as List<dynamic>,
    );
  }
}
