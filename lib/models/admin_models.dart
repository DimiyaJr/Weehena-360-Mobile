class AdminUserModel {
  const AdminUserModel({
    required this.id,
    required this.username,
    required this.name,
    required this.role,
    required this.email,
    this.isActive = true,
  });

  final String id;
  final String username;
  final String name;
  final String role;
  final String email;
  final bool isActive;

  factory AdminUserModel.fromJson(Map<String, dynamic> json) {
    return AdminUserModel(
      id: json['id']?.toString() ?? '',
      username: json['username'] as String? ?? '',
      name: json['name'] as String? ?? '',
      role: json['role'] as String? ?? '',
      email: json['email'] as String? ?? '',
      isActive: json['is_active'] as bool? ?? true,
    );
  }
}

class PasswordResetRequestModel {
  const PasswordResetRequestModel({
    required this.id,
    required this.username,
    required this.email,
    required this.requestedAt,
    this.status = 'Pending',
  });

  final String id;
  final String username;
  final String email;
  final DateTime requestedAt;
  final String status;
}

class TaxInvoiceModel {
  const TaxInvoiceModel({
    required this.id,
    required this.invoiceNumber,
    required this.customerName,
    required this.orderId,
    required this.amount,
    required this.vatAmount,
    required this.issuedAt,
  });

  final String id;
  final String invoiceNumber;
  final String customerName;
  final String orderId;
  final double amount;
  final double vatAmount;
  final DateTime issuedAt;
}
