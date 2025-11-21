import 'package:equatable/equatable.dart';

class PmproMembershipResponseEntity extends Equatable {
  final String id;
  final String subscriptionId;
  final String name;
  final String description;
  final String confirmation;
  final String expirationNumber;
  final String expirationPeriod;
  final String allowSignups;
  final double initialPayment;
  final double billingAmount;
  final String cycleNumber;
  final String cyclePeriod;
  final String billingLimit;
  final double trialAmount;
  final String trialLimit;
  final String codeId;
  final String startDate;
  final String? endDate;
  final List<dynamic> categories;

  const PmproMembershipResponseEntity({
    required this.id,
    required this.subscriptionId,
    required this.name,
    required this.description,
    required this.confirmation,
    required this.expirationNumber,
    required this.expirationPeriod,
    required this.allowSignups,
    required this.initialPayment,
    required this.billingAmount,
    required this.cycleNumber,
    required this.cyclePeriod,
    required this.billingLimit,
    required this.trialAmount,
    required this.trialLimit,
    required this.codeId,
    required this.startDate,
    this.endDate,
    required this.categories,
  });

  @override
  List<Object?> get props => [
    id,
    subscriptionId,
    name,
    description,
    confirmation,
    expirationNumber,
    expirationPeriod,
    allowSignups,
    initialPayment,
    billingAmount,
    cycleNumber,
    cyclePeriod,
    billingLimit,
    trialAmount,
    trialLimit,
    codeId,
    startDate,
    endDate,
    categories,
  ];
}
