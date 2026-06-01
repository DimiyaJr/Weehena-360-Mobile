class OnDemandOrderModel {
  const OnDemandOrderModel({
    required this.id,
    required this.receiptNumber,
    required this.customerName,
    required this.status,
    required this.totalAmount,
    required this.collectedAmount,
    required this.createdAt,
    this.customerId,
    this.salesRepId,
    this.salesRepName,
    this.vatAmount = 0,
    this.items = const [],
    this.paymentStatus = 'Unpaid',
  });

  final String id;
  final String receiptNumber;
  final String? customerId;
  final String customerName;
  final String status;
  final double totalAmount;
  final double collectedAmount;
  final double vatAmount;
  final DateTime createdAt;
  final String? salesRepId;
  final String? salesRepName;
  final String paymentStatus;
  final List<OnDemandItemModel> items;

  double get remainingBalance => totalAmount - collectedAmount;
  bool get isFullyPaid => remainingBalance <= 0.01;
  bool get isOngoing => !isFullyPaid && status != 'Cancelled';

  factory OnDemandOrderModel.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List<dynamic>? ?? [];
    return OnDemandOrderModel(
      id: json['id']?.toString() ?? '',
      receiptNumber: json['receipt_number'] as String? ?? '',
      customerId: json['customer_id']?.toString(),
      customerName: json['customer_name'] as String? ?? '',
      status: json['status'] as String? ?? 'Completed',
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0,
      collectedAmount: (json['collected_amount'] as num?)?.toDouble() ?? 0,
      vatAmount: (json['vat_amount'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      salesRepId: json['sales_rep_id']?.toString(),
      salesRepName: json['sales_rep_name'] as String?,
      paymentStatus: json['payment_status'] as String? ?? 'Unpaid',
      items: itemsJson
          .map((e) => OnDemandItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class OnDemandItemModel {
  const OnDemandItemModel({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
  });

  final String productId;
  final String productName;
  final double quantity;
  final double unitPrice;

  double get lineTotal => quantity * unitPrice;

  factory OnDemandItemModel.fromJson(Map<String, dynamic> json) {
    return OnDemandItemModel(
      productId: json['product_id']?.toString() ?? '',
      productName: json['product_name'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0,
    );
  }
}

class SalesRepAssignmentModel {
  const SalesRepAssignmentModel({
    required this.productId,
    required this.productName,
    required this.assignedQuantity,
    required this.remainingQuantity,
    required this.unit,
  });

  final String productId;
  final String productName;
  final double assignedQuantity;
  final double remainingQuantity;
  final String unit;
}
