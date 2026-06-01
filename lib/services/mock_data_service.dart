import '../models/admin_models.dart';
import '../models/customer_model.dart';
import '../models/dashboard_stats.dart';
import '../models/on_demand_order_model.dart';
import '../models/order_item_model.dart';
import '../models/order_model.dart';
import '../models/payment_model.dart';
import '../models/product_model.dart';
import '../models/report_models.dart';
import '../models/user_model.dart';
import '../models/vehicle_model.dart';
import '../utils/constants.dart';

/// In-memory mock data for development; mirrors expected API shapes.
class MockDataService {
  static final MockDataService instance = MockDataService._();
  MockDataService._();

  UserModel? _currentUser;
  final List<OrderModel> _orders = [];
  final List<ProductModel> _products = [];
  final List<CustomerModel> _customers = [];
  final List<OnDemandOrderModel> _onDemandOrders = [];
  final List<VehicleModel> _vehicles = [];
  final List<AdminUserModel> _adminUsers = [];
  final List<SalesRepAssignmentModel> _assignments = [];
  final List<TaxInvoiceModel> _taxInvoices = [];
  final List<PasswordResetRequestModel> _passwordResets = [];

  bool get isInitialized => _products.isNotEmpty;

  void init() {
    if (isInitialized) return;
    _seedProducts();
    _seedCustomers();
    _seedOrders();
    _seedOnDemand();
    _seedVehicles();
    _seedAdmin();
    _seedAssignments();
    _seedTaxInvoices();
  }

  void _seedProducts() {
    _products.addAll([
      ProductModel(
        id: 'p1',
        name: 'Broiler Chicken',
        sku: 'BR-001',
        category: 'Poultry',
        stockQuantity: 1200,
        unit: 'kg',
        basePrice: 185,
        lowStockThreshold: 200,
        criticalStockThreshold: 50,
        priceTiers: const [
          PriceTier(name: 'Retail', price: 185, minQuantity: 0),
          PriceTier(name: 'Wholesale', price: 175, minQuantity: 100),
          PriceTier(name: 'Bulk', price: 168, minQuantity: 500),
        ],
      ),
      ProductModel(
        id: 'p2',
        name: 'Layer Feed',
        sku: 'LF-002',
        category: 'Feed',
        stockQuantity: 45,
        unit: 'bags',
        basePrice: 2200,
        lowStockThreshold: 100,
        criticalStockThreshold: 30,
      ),
      ProductModel(
        id: 'p3',
        name: 'Day Old Chicks',
        sku: 'DOC-003',
        category: 'Poultry',
        stockQuantity: 15,
        unit: 'units',
        basePrice: 42,
        lowStockThreshold: 50,
        criticalStockThreshold: 20,
      ),
      ProductModel(
        id: 'p4',
        name: 'Eggs (Tray)',
        sku: 'EGG-004',
        category: 'Produce',
        stockQuantity: 800,
        unit: 'trays',
        basePrice: 95,
      ),
    ]);
  }

  void _seedCustomers() {
    _customers.addAll([
      const CustomerModel(
        id: 'c1',
        name: 'Green Valley Restaurant',
        phone: '+91 98765 43210',
        email: 'orders@greenvalley.com',
        address: '12 Market Road, Pune',
        paymentLimit: 50000,
        outstandingBalance: 12000,
        totalOrders: 24,
      ),
      const CustomerModel(
        id: 'c2',
        name: 'Sunrise Hotels',
        phone: '+91 91234 56789',
        address: '45 Highway Lane, Mumbai',
        paymentLimit: 100000,
        totalOrders: 18,
      ),
      const CustomerModel(
        id: 'c3',
        name: 'Local Retailer - Ravi',
        phone: '+91 99887 76655',
        totalOrders: 8,
      ),
    ]);
  }

  void _seedOrders() {
    final now = DateTime.now();
    _orders.addAll([
      OrderModel(
        id: 'ORD-1001',
        orderDisplayId: 'WF-1001',
        customerId: 'c1',
        customerName: 'Green Valley Restaurant',
        status: OrderStatus.confirmed,
        assignedTo: 'sales_rep_1',
        vehicleNumber: 'MH-12-AB-1234',
        isVatApplicable: true,
        vatAmount: 3330,
        deliveryAddress: '12 Market Road, Pune',
        paymentStatus: 'Partial',
        paidAmount: 5000,
        totalAmount: 18500,
        createdAt: now.subtract(const Duration(hours: 2)),
        items: const [
          OrderItemModel(
            id: 'oi1',
            productId: 'p1',
            productName: 'Broiler Chicken',
            quantity: 100,
            unitPrice: 185,
          ),
        ],
        payments: [
          PaymentModel(
            id: 'pay1',
            amount: 5000,
            method: 'UPI',
            paidAt: now.subtract(const Duration(hours: 1)),
            receiptNumber: 'RCP-001',
          ),
        ],
      ),
      OrderModel(
        id: 'ORD-1002',
        customerId: 'c2',
        customerName: 'Sunrise Hotels',
        status: OrderStatus.loading,
        vehicleNumber: 'MH-01-XY-9876',
        paymentStatus: 'Unpaid',
        totalAmount: 44000,
        createdAt: now.subtract(const Duration(hours: 5)),
        items: const [
          OrderItemModel(
            id: 'oi2',
            productId: 'p2',
            productName: 'Layer Feed',
            quantity: 20,
            unitPrice: 2200,
            loadedQuantity: 15,
          ),
        ],
      ),
      OrderModel(
        id: 'ORD-1003',
        customerId: 'c3',
        customerName: 'Local Retailer - Ravi',
        status: OrderStatus.delivered,
        paymentStatus: 'Paid',
        paidAmount: 9500,
        totalAmount: 9500,
        createdAt: now.subtract(const Duration(days: 1)),
        items: const [
          OrderItemModel(
            id: 'oi3',
            productId: 'p4',
            productName: 'Eggs (Tray)',
            quantity: 100,
            unitPrice: 95,
            finalWeight: 100,
          ),
        ],
      ),
    ]);
  }

  Future<void> simulateDelay([int ms = 400]) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  Future<Map<String, dynamic>> login(String username, String password) async {
    await simulateDelay();
    if (username.isEmpty || password.length < 4) {
      throw Exception('Invalid username or password');
    }
    _currentUser = UserModel(
      id: 'u1',
      username: username,
      name: 'Demo User',
      email: '$username@weehenafarms.com',
      role: _roleFromUsername(username),
    );
    return {
      'token': 'mock_jwt_token_${DateTime.now().millisecondsSinceEpoch}',
      'user': _currentUser!.toJson(),
    };
  }

  UserModel? get currentUser => _currentUser;

  DashboardStats getDashboardStats() {
    final now = DateTime.now();
    return DashboardStats(
      totalProducts: _products.length,
      lowStockItems: _products.where((p) => p.stockLevel != StockLevel.good).length,
      todaysOrders: _orders
          .where((o) => o.createdAt.day == now.day && o.createdAt.month == now.month)
          .length,
      todaysRevenue: _orders
          .where((o) => o.createdAt.day == now.day)
          .fold<double>(0, (sum, o) => sum + o.paidAmount),
      revenueTrend: List.generate(7, (i) {
        final d = now.subtract(Duration(days: 6 - i));
        return RevenueDataPoint(
          date: d,
          amount: 15000 + (i * 2500) + (i % 3) * 1000,
        );
      }),
    );
  }

  List<OrderModel> get orders => List.unmodifiable(_orders);
  List<ProductModel> get products => List.unmodifiable(_products);
  List<CustomerModel> get customers => List.unmodifiable(_customers);

  void addOrder(OrderModel order) => _orders.insert(0, order);

  void setOrder(int index, OrderModel order) => _orders[index] = order;

  int orderIndex(String id) => _orders.indexWhere((o) => o.id == id);

  void addProduct(ProductModel product) => _products.add(product);

  void setProduct(int index, ProductModel product) =>
      _products[index] = product;

  int productIndex(String id) => _products.indexWhere((p) => p.id == id);

  void removeProduct(String id) => _products.removeWhere((p) => p.id == id);

  void addCustomer(CustomerModel customer) => _customers.add(customer);

  void setCustomer(int index, CustomerModel customer) =>
      _customers[index] = customer;

  void removeCustomer(String id) =>
      _customers.removeWhere((c) => c.id == id);

  int customerIndex(String id) => _customers.indexWhere((c) => c.id == id);

  List<SalesReportRow> getSalesReport(DateTime from, DateTime to) {
    return List.generate(to.difference(from).inDays.clamp(1, 30), (i) {
      return SalesReportRow(
        date: from.add(Duration(days: i)),
        orderCount: 5 + i % 4,
        revenue: 12000 + i * 800,
        itemsSold: 200 + i * 15,
      );
    });
  }

  List<TopProductReport> getTopProducts() {
    return _products
        .map((p) => TopProductReport(
              productId: p.id,
              productName: p.name,
              quantitySold: 100 + p.stockQuantity * 0.1,
              revenue: p.basePrice * 50,
            ))
        .toList();
  }

  DayEndReport getDayEndReport() {
    return DayEndReport(
      date: DateTime.now(),
      ordersCompleted: 8,
      totalRevenue: 72000,
      cashCollected: 45000,
      pendingCollections: 27000,
    );
  }

  String _roleFromUsername(String username) {
    final u = username.toLowerCase();
    if (u.contains('super')) return UserRoles.superAdmin;
    if (u.contains('security')) return UserRoles.securityGuard;
    if (u.contains('manager')) return UserRoles.orderManager;
    if (u.contains('finance')) return UserRoles.financeAdmin;
    if (u.contains('admin')) return UserRoles.admin;
    if (u.contains('sales')) return UserRoles.salesRep;
    return UserRoles.salesRep;
  }

  void _seedOnDemand() {
    final now = DateTime.now();
    _onDemandOrders.addAll([
      OnDemandOrderModel(
        id: 'od1',
        receiptNumber: 'OD-RCP-001',
        customerName: 'Walk-in Customer',
        status: 'Completed',
        totalAmount: 4500,
        collectedAmount: 4500,
        vatAmount: 810,
        createdAt: now.subtract(const Duration(hours: 3)),
        salesRepName: 'Demo Rep',
        paymentStatus: 'Paid',
        items: const [
          OnDemandItemModel(
            productId: 'p4',
            productName: 'Eggs (Tray)',
            quantity: 50,
            unitPrice: 90,
          ),
        ],
      ),
      OnDemandOrderModel(
        id: 'od2',
        receiptNumber: 'OD-RCP-002',
        customerId: 'c3',
        customerName: 'Local Retailer - Ravi',
        status: 'Pending',
        totalAmount: 3200,
        collectedAmount: 1000,
        vatAmount: 576,
        createdAt: now.subtract(const Duration(hours: 1)),
        salesRepName: 'Demo Rep',
        paymentStatus: 'Partial',
        items: const [
          OnDemandItemModel(
            productId: 'p1',
            productName: 'Broiler Chicken',
            quantity: 15,
            unitPrice: 185,
          ),
        ],
      ),
    ]);
  }

  void _seedVehicles() {
    _vehicles.addAll([
      const VehicleModel(id: 'v1', number: 'MH-12-AB-1234', driverName: 'Ramesh'),
      const VehicleModel(id: 'v2', number: 'MH-01-XY-9876', driverName: 'Suresh'),
      const VehicleModel(id: 'v3', number: 'MH-14-CD-5678', driverName: 'Anil'),
    ]);
  }

  void _seedAdmin() {
    _adminUsers.addAll([
      const AdminUserModel(
        id: 'u1',
        username: 'admin',
        name: 'System Admin',
        role: UserRoles.admin,
        email: 'admin@weehenafarms.com',
      ),
      const AdminUserModel(
        id: 'u2',
        username: 'sales_rep',
        name: 'Sales Representative',
        role: UserRoles.salesRep,
        email: 'sales@weehenafarms.com',
      ),
    ]);
    _passwordResets.add(
      PasswordResetRequestModel(
        id: 'pr1',
        username: 'sales_rep',
        email: 'sales@weehenafarms.com',
        requestedAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
    );
  }

  void _seedAssignments() {
    _assignments.addAll([
      const SalesRepAssignmentModel(
        productId: 'p1',
        productName: 'Broiler Chicken',
        assignedQuantity: 200,
        remainingQuantity: 85,
        unit: 'kg',
      ),
      const SalesRepAssignmentModel(
        productId: 'p4',
        productName: 'Eggs (Tray)',
        assignedQuantity: 100,
        remainingQuantity: 42,
        unit: 'trays',
      ),
    ]);
  }

  void _seedTaxInvoices() {
    _taxInvoices.addAll([
      TaxInvoiceModel(
        id: 'ti1',
        invoiceNumber: 'INV-2026-001',
        customerName: 'Green Valley Restaurant',
        orderId: 'ORD-1001',
        amount: 18500,
        vatAmount: 3330,
        issuedAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ]);
  }

  List<OnDemandOrderModel> get onDemandOrders => List.unmodifiable(_onDemandOrders);
  List<OnDemandOrderModel> get completedOnDemand =>
      _onDemandOrders.where((o) => o.isFullyPaid).toList();
  List<OnDemandOrderModel> get ongoingOnDemand =>
      _onDemandOrders.where((o) => o.isOngoing).toList();
  List<VehicleModel> get vehicles => List.unmodifiable(_vehicles);
  List<AdminUserModel> get adminUsers => List.unmodifiable(_adminUsers);
  List<SalesRepAssignmentModel> get salesRepAssignments =>
      List.unmodifiable(_assignments);
  List<TaxInvoiceModel> get taxInvoices => List.unmodifiable(_taxInvoices);
  List<PasswordResetRequestModel> get passwordResetRequests =>
      List.unmodifiable(_passwordResets);

  void addOnDemandOrder(OnDemandOrderModel order) =>
      _onDemandOrders.insert(0, order);

  void updateOnDemand(int index, OnDemandOrderModel order) =>
      _onDemandOrders[index] = order;

  int onDemandIndex(String id) =>
      _onDemandOrders.indexWhere((o) => o.id == id);
}
