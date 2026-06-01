class CustomerModel {
  const CustomerModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.address,
    this.paymentLimit,
    this.outstandingBalance = 0,
    this.totalOrders = 0,
    this.paymentCategory,
    this.isVatRegistered = false,
    this.companyName,
  });

  final String id;
  final String? companyName;
  final String? paymentCategory;
  final bool isVatRegistered;
  final String name;
  final String phone;
  final String? email;
  final String? address;
  final double? paymentLimit;
  final double outstandingBalance;
  final int totalOrders;

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String?,
      address: json['address'] as String?,
      paymentLimit: (json['payment_limit'] as num?)?.toDouble(),
      outstandingBalance:
          (json['outstanding_balance'] as num?)?.toDouble() ?? 0,
      totalOrders: (json['total_orders'] as num?)?.toInt() ?? 0,
      paymentCategory: json['payment_category'] as String?,
      isVatRegistered: json['is_vat_registered'] as bool? ?? false,
      companyName: json['company_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'email': email,
        'address': address,
        'payment_limit': paymentLimit,
        'outstanding_balance': outstandingBalance,
        'total_orders': totalOrders,
      };

  CustomerModel copyWith({
    String? name,
    String? phone,
    String? email,
    String? address,
    double? paymentLimit,
  }) {
    return CustomerModel(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      paymentLimit: paymentLimit ?? this.paymentLimit,
      outstandingBalance: outstandingBalance,
      totalOrders: totalOrders,
    );
  }
}
