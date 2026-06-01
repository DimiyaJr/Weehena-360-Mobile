/// User roles matching the web inventory system.
class UserRoles {
  UserRoles._();

  static const String superAdmin = 'Super Admin';
  static const String admin = 'Admin';
  static const String salesRep = 'Sales Rep';
  static const String orderManager = 'Order Manager';
  static const String securityGuard = 'Security Guard';
  static const String financeAdmin = 'Finance Admin';

  static const List<String> all = [
    superAdmin,
    admin,
    salesRep,
    orderManager,
    securityGuard,
    financeAdmin,
  ];
}

class OrderStatus {
  OrderStatus._();

  static const String pending = 'Pending';
  static const String confirmed = 'Confirmed';
  static const String loading = 'Loading';
  static const String loaded = 'Loaded';
  static const String securityCheck = 'Security Check';
  static const String inTransit = 'In Transit';
  static const String delivered = 'Delivered';
  static const String cancelled = 'Cancelled';
  static const String transferred = 'Transferred';

  static const List<String> all = [
    pending,
    confirmed,
    loading,
    loaded,
    securityCheck,
    inTransit,
    delivered,
    cancelled,
    transferred,
  ];

  static const List<String> active = [
    pending,
    confirmed,
    loading,
    loaded,
    securityCheck,
    inTransit,
  ];
}

class StockLevel {
  StockLevel._();

  static const String good = 'good';
  static const String low = 'low';
  static const String critical = 'critical';
}
