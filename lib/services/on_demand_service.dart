import '../config/api_config.dart';
import '../config/app_config.dart';
import '../models/on_demand_order_model.dart';
import 'api_service.dart';
import 'mock_data_service.dart';

class OnDemandService {
  OnDemandService({required ApiService api}) : _api = api;

  final ApiService _api;
  final _mock = MockDataService.instance;

  Future<List<OnDemandOrderModel>> getOrders({bool? ongoing}) async {
    if (AppConfig.useMockData) {
      _mock.init();
      await _mock.simulateDelay();
      if (ongoing == true) return _mock.ongoingOnDemand;
      if (ongoing == false) return _mock.completedOnDemand;
      return _mock.onDemandOrders;
    }

    final data = await _api.get(ApiConfig.onDemand);
    final list = (data is Map ? data['data'] : data) as List<dynamic>;
    return list
        .map((e) => OnDemandOrderModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<OnDemandOrderModel> createSale(Map<String, dynamic> payload) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      final items = (payload['items'] as List)
          .map((e) => OnDemandItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final subtotal = items.fold<double>(0, (s, i) => s + i.lineTotal);
      const vatRate = 0.18;
      final vat = subtotal * vatRate;
      final order = OnDemandOrderModel(
        id: 'od${_mock.onDemandOrders.length + 1}',
        receiptNumber: 'OD-RCP-${100 + _mock.onDemandOrders.length}',
        customerId: payload['customer_id'] as String?,
        customerName: payload['customer_name'] as String? ?? 'Walk-in',
        status: 'Pending',
        totalAmount: subtotal + vat,
        collectedAmount: (payload['collected_amount'] as num?)?.toDouble() ?? 0,
        vatAmount: vat,
        createdAt: DateTime.now(),
        salesRepName: payload['sales_rep_name'] as String?,
        paymentStatus: 'Partial',
        items: items,
      );
      _mock.addOnDemandOrder(order);
      return order;
    }

    final data = await _api.post(ApiConfig.onDemand, body: payload);
    return OnDemandOrderModel.fromJson(data as Map<String, dynamic>);
  }

  Future<OnDemandOrderModel> collectPayment(
    String id,
    double amount,
    String method,
  ) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      final idx = _mock.onDemandIndex(id);
      final o = _mock.onDemandOrders[idx];
      final paid = o.collectedAmount + amount;
      final updated = OnDemandOrderModel(
        id: o.id,
        receiptNumber: o.receiptNumber,
        customerId: o.customerId,
        customerName: o.customerName,
        status: paid >= o.totalAmount ? 'Completed' : o.status,
        totalAmount: o.totalAmount,
        collectedAmount: paid,
        vatAmount: o.vatAmount,
        createdAt: o.createdAt,
        salesRepId: o.salesRepId,
        salesRepName: o.salesRepName,
        paymentStatus: paid >= o.totalAmount ? 'Paid' : 'Partial',
        items: o.items,
      );
      _mock.updateOnDemand(idx, updated);
      return updated;
    }

    final data = await _api.post('${ApiConfig.onDemand}/$id/payment', body: {
      'amount': amount,
      'payment_method': method,
    });
    return OnDemandOrderModel.fromJson(data as Map<String, dynamic>);
  }

  Future<List<SalesRepAssignmentModel>> getAssignments() async {
    if (AppConfig.useMockData) {
      _mock.init();
      await _mock.simulateDelay();
      return _mock.salesRepAssignments;
    }
    final data = await _api.get('${ApiConfig.onDemand}/assignments');
    final list = (data is Map ? data['data'] : data) as List<dynamic>;
    return list
        .map((e) => SalesRepAssignmentModel(
              productId: e['product_id'] as String,
              productName: e['product_name'] as String,
              assignedQuantity: (e['assigned_quantity'] as num).toDouble(),
              remainingQuantity: (e['remaining_quantity'] as num).toDouble(),
              unit: e['unit'] as String? ?? 'kg',
            ))
        .toList();
  }
}
