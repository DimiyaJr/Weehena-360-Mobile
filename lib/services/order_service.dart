import '../config/app_config.dart';
import '../models/order_item_model.dart';
import '../models/order_model.dart';
import '../models/payment_model.dart';
import 'api_service.dart';
import 'mock_data_service.dart';

class OrderService {
  OrderService({required ApiService api}) : _api = api;

  final ApiService _api;
  final _mock = MockDataService.instance;

  Future<List<OrderModel>> getOrders({
    String? status,
    DateTime? fromDate,
    String? customerId,
    String? search,
  }) async {
    if (AppConfig.useMockData) {
      _mock.init();
      await _mock.simulateDelay();
      var list = _mock.orders;
      if (status != null && status.isNotEmpty) {
        list = list.where((o) => o.status == status).toList();
      }
      if (customerId != null) {
        list = list.where((o) => o.customerId == customerId).toList();
      }
      if (search != null && search.isNotEmpty) {
        final q = search.toLowerCase();
        list = list
            .where((o) =>
                o.id.toLowerCase().contains(q) ||
                o.customerName.toLowerCase().contains(q) ||
                (o.vehicleNumber?.toLowerCase().contains(q) ?? false))
            .toList();
      }
      return list;
    }

    final query = <String, String>{};
    if (status != null) query['status'] = status;
    if (fromDate != null) query['from'] = fromDate.toIso8601String();
    if (customerId != null) query['customer_id'] = customerId;
    if (search != null) query['search'] = search;

    final data = await _api.get('/api/orders', query: query, cacheKey: 'orders');
    final list = (data is Map ? data['data'] : data) as List<dynamic>;
    return list
        .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<OrderModel> getOrder(String id) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      return _mock.orders.firstWhere((o) => o.id == id);
    }

    final data = await _api.get('/api/orders/$id', cacheKey: 'order_$id');
    return OrderModel.fromJson(data as Map<String, dynamic>);
  }

  Future<OrderModel> createOrder(Map<String, dynamic> payload) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      final items = (payload['items'] as List)
          .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final total = items.fold<double>(0, (s, i) => s + i.lineTotal);
      final order = OrderModel(
        id: 'ORD-${1000 + _mock.orders.length + 1}',
        customerId: payload['customer_id'] as String,
        customerName: payload['customer_name'] as String? ?? '',
        status: 'Pending',
        items: items,
        createdAt: DateTime.now(),
        vehicleNumber: payload['vehicle_number'] as String?,
        deliveryAddress: payload['delivery_address'] as String?,
        totalAmount: total,
      );
      _mock.addOrder(order);
      return order;
    }

    final data = await _api.post('/api/orders', body: payload);
    return OrderModel.fromJson(data as Map<String, dynamic>);
  }

  Future<OrderModel> updateStatus(String id, String status) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      final idx = _mock.orderIndex(id);
      final updated = _mock.orders[idx].copyWith(status: status);
      _mock.setOrder(idx, updated);
      return updated;
    }

    final data = await _api.put('/api/orders/$id/status', body: {'status': status});
    return OrderModel.fromJson(data as Map<String, dynamic>);
  }

  Future<OrderModel> collectPayment(
    String orderId, {
    required double amount,
    required String method,
    String? notes,
  }) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      final idx = _mock.orderIndex(orderId);
      final order = _mock.orders[idx];
      final payment = PaymentModel(
        id: 'pay-${DateTime.now().millisecondsSinceEpoch}',
        amount: amount,
        method: method,
        paidAt: DateTime.now(),
        receiptNumber: 'RCP-${order.payments.length + 1}',
        notes: notes,
      );
      final paid = order.paidAmount + amount;
      final status = paid >= order.totalAmount ? 'Paid' : 'Partial';
      final updated = order.copyWith(
        payments: [...order.payments, payment],
        paidAmount: paid,
        paymentStatus: status,
      );
      _mock.setOrder(idx, OrderModel(
        id: updated.id,
        customerId: updated.customerId,
        customerName: updated.customerName,
        status: updated.status,
        items: updated.items,
        createdAt: updated.createdAt,
        vehicleNumber: updated.vehicleNumber,
        deliveryAddress: updated.deliveryAddress,
        paymentStatus: status,
        payments: updated.payments,
        paidAmount: paid,
        totalAmount: updated.totalAmount,
        securityChecked: updated.securityChecked,
        securityNotes: updated.securityNotes,
        deliveryDate: updated.deliveryDate,
      ));
      return _mock.orders[idx];
    }

    final data = await _api.post('/api/orders/$orderId/payment', body: {
      'amount': amount,
      'method': method,
      'notes': notes,
    });
    return OrderModel.fromJson(data as Map<String, dynamic>);
  }

  Future<OrderModel> updateSecurityCheck(
    String orderId, {
    required bool passed,
    String? notes,
  }) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      final idx = _mock.orderIndex(orderId);
      final order = _mock.orders[idx];
      final updated = OrderModel(
        id: order.id,
        customerId: order.customerId,
        customerName: order.customerName,
        status: passed ? 'In Transit' : order.status,
        items: order.items,
        createdAt: order.createdAt,
        vehicleNumber: order.vehicleNumber,
        deliveryAddress: order.deliveryAddress,
        paymentStatus: order.paymentStatus,
        payments: order.payments,
        paidAmount: order.paidAmount,
        totalAmount: order.totalAmount,
        securityChecked: passed,
        securityNotes: notes,
        deliveryDate: order.deliveryDate,
      );
      _mock.setOrder(idx, updated);
      return updated;
    }

    final data = await _api.put('/api/orders/$orderId/status', body: {
      'security_checked': passed,
      'security_notes': notes,
      'status': passed ? 'In Transit' : null,
    });
    return OrderModel.fromJson(data as Map<String, dynamic>);
  }

  Future<OrderModel> updateLoadedQuantities(
    String orderId,
    List<OrderItemModel> items,
  ) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      final idx = _mock.orderIndex(orderId);
      final order = _mock.orders[idx];
      final updated = order.copyWith(items: items);
      _mock.setOrder(idx, OrderModel(
        id: updated.id,
        customerId: updated.customerId,
        customerName: updated.customerName,
        status: updated.status,
        items: items,
        createdAt: updated.createdAt,
        vehicleNumber: updated.vehicleNumber,
        deliveryAddress: updated.deliveryAddress,
        paymentStatus: updated.paymentStatus,
        payments: updated.payments,
        paidAmount: updated.paidAmount,
        totalAmount: updated.totalAmount,
        securityChecked: updated.securityChecked,
        securityNotes: updated.securityNotes,
        deliveryDate: updated.deliveryDate,
      ));
      return _mock.orders[idx];
    }

    final data = await _api.put('/api/orders/$orderId', body: {
      'items': items.map((e) => e.toJson()).toList(),
    });
    return OrderModel.fromJson(data as Map<String, dynamic>);
  }
}
