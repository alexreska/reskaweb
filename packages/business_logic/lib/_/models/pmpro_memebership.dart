class PMPROMemebership {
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

  PMPROMemebership({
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

  factory PMPROMemebership.fromJson(Map<String, dynamic> json) {
    return PMPROMemebership(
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
