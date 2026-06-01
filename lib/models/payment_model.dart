class PaymentModel {
  const PaymentModel({
    required this.id,
    required this.amount,
    required this.method,
    required this.paidAt,
    this.receiptNumber,
    this.notes,
  });

  final String id;
  final double amount;
  final String method;
  final DateTime paidAt;
  final String? receiptNumber;
  final String? notes;

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      method: json['method'] as String? ?? 'Cash',
      paidAt: DateTime.tryParse(json['paid_at'] as String? ?? '') ??
          DateTime.now(),
      receiptNumber: json['receipt_number'] as String?,
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'method': method,
        'paid_at': paidAt.toIso8601String(),
        'receipt_number': receiptNumber,
        'notes': notes,
      };
}
