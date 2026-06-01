import '../utils/constants.dart';
import 'order_item_model.dart';
import 'payment_model.dart';

class OrderModel {
  const OrderModel({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.status,
    required this.items,
    required this.createdAt,
    this.vehicleNumber,
    this.deliveryAddress,
    this.paymentStatus = 'Unpaid',
    this.payments = const [],
    this.paidAmount = 0,
    this.totalAmount = 0,
    this.securityChecked = false,
    this.securityNotes,
    this.deliveryDate,
    this.orderDisplayId,
    this.assignedTo,
    this.vatAmount = 0,
    this.isVatApplicable = false,
    this.isTransferred = false,
    this.completedAt,
  });

  final String id;
  final String? orderDisplayId;
  final String? assignedTo;
  final double vatAmount;
  final bool isVatApplicable;
  final bool isTransferred;
  final DateTime? completedAt;
  final String customerId;
  final String customerName;
  final String status;
  final List<OrderItemModel> items;
  final DateTime createdAt;
  final String? vehicleNumber;
  final String? deliveryAddress;
  final String paymentStatus;
  final List<PaymentModel> payments;
  final double paidAmount;
  final double totalAmount;
  final bool securityChecked;
  final String? securityNotes;
  final DateTime? deliveryDate;

  double get balanceDue => totalAmount - paidAmount;
  double get collectedAmount => paidAmount;
  String get displayId => orderDisplayId ?? id;
  bool get isFullyPaid => balanceDue <= 0.01;
  bool get isActive => OrderStatus.active.contains(status);

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final itemsJson = json['items'] as List<dynamic>? ?? [];
    final paymentsJson = json['payments'] as List<dynamic>? ?? [];
    return OrderModel(
      id: json['id']?.toString() ?? '',
      customerId: json['customer_id']?.toString() ?? '',
      customerName: json['customer_name'] as String? ?? '',
      status: json['status'] as String? ?? 'Pending',
      items: itemsJson
          .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      vehicleNumber: json['vehicle_number'] as String?,
      deliveryAddress: json['delivery_address'] as String?,
      paymentStatus: json['payment_status'] as String? ?? 'Unpaid',
      payments: paymentsJson
          .map((e) => PaymentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0,
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0,
      securityChecked: json['security_checked'] as bool? ?? false,
      securityNotes: json['security_notes'] as String?,
      deliveryDate: json['delivery_date'] != null
          ? DateTime.tryParse(json['delivery_date'] as String)
          : null,
      orderDisplayId: json['order_display_id'] as String?,
      assignedTo: json['assigned_to'] as String? ??
          json['assigned_user']?['username'] as String?,
      vatAmount: (json['vat_amount'] as num?)?.toDouble() ?? 0,
      isVatApplicable: json['is_vat_applicable'] as bool? ?? false,
      isTransferred: json['is_transferred'] as bool? ?? false,
      completedAt: json['completed_at'] != null
          ? DateTime.tryParse(json['completed_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'customer_id': customerId,
        'customer_name': customerName,
        'status': status,
        'items': items.map((e) => e.toJson()).toList(),
        'created_at': createdAt.toIso8601String(),
        'vehicle_number': vehicleNumber,
        'delivery_address': deliveryAddress,
        'payment_status': paymentStatus,
        'payments': payments.map((e) => e.toJson()).toList(),
        'paid_amount': paidAmount,
        'total_amount': totalAmount,
        'security_checked': securityChecked,
        'security_notes': securityNotes,
        'delivery_date': deliveryDate?.toIso8601String(),
      };

  OrderModel copyWith({
    String? status,
    List<OrderItemModel>? items,
    String? paymentStatus,
    List<PaymentModel>? payments,
    double? paidAmount,
    bool? securityChecked,
    String? securityNotes,
  }) {
    return OrderModel(
      id: id,
      customerId: customerId,
      customerName: customerName,
      status: status ?? this.status,
      items: items ?? this.items,
      createdAt: createdAt,
      vehicleNumber: vehicleNumber,
      deliveryAddress: deliveryAddress,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      payments: payments ?? this.payments,
      paidAmount: paidAmount ?? this.paidAmount,
      totalAmount: totalAmount,
      securityChecked: securityChecked ?? this.securityChecked,
      securityNotes: securityNotes ?? this.securityNotes,
      deliveryDate: deliveryDate,
    );
  }
}
