class PaymentMethodInfo {
  const PaymentMethodInfo({
    required this.id,
    required this.brand,
    required this.last4,
    required this.expMonth,
    required this.expYear,
  });

  final String id;
  final String brand;
  final String last4;
  final int expMonth;
  final int expYear;

  factory PaymentMethodInfo.fromJson(Map<String, dynamic> json) =>
      PaymentMethodInfo(
        id: json['id'] as String? ?? '',
        brand: json['brand'] as String? ?? '',
        last4: json['last4'] as String? ?? '',
        expMonth: (json['exp_month'] as num?)?.toInt() ?? 0,
        expYear: (json['exp_year'] as num?)?.toInt() ?? 0,
      );

  String get expFormatted =>
      '${expMonth.toString().padLeft(2, '0')}/${expYear.toString().substring(2)}';
}
