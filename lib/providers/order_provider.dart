import 'package:flutter/foundation.dart';

import '../models/order_item_model.dart';
import '../models/order_model.dart';
import '../services/api_exception.dart';
import '../services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  OrderProvider({required OrderService orderService})
      : _orderService = orderService;

  final OrderService _orderService;

  List<OrderModel> _orders = [];
  OrderModel? _selectedOrder;
  bool _isLoading = false;
  String? _error;
  String? _statusFilter;
  String _searchQuery = '';

  List<OrderModel> get orders => _orders;
  OrderModel? get selectedOrder => _selectedOrder;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get statusFilter => _statusFilter;
  String get searchQuery => _searchQuery;

  Future<void> loadOrders({bool force = false}) async {
    if (_isLoading && !force) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _orders = await _orderService.getOrders(
        status: _statusFilter,
        search: _searchQuery.isEmpty ? null : _searchQuery,
      );
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Failed to load orders';
    }
    _isLoading = false;
    notifyListeners();
  }

  void setStatusFilter(String? status) {
    _statusFilter = status;
    loadOrders(force: true);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    loadOrders(force: true);
  }

  Future<void> loadOrderDetail(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _selectedOrder = await _orderService.getOrder(id);
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Failed to load order';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> updateStatus(String id, String status) async {
    try {
      _selectedOrder = await _orderService.updateStatus(id, status);
      await loadOrders(force: true);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Failed to update status';
    }
    notifyListeners();
    return false;
  }

  Future<bool> createOrder(Map<String, dynamic> payload) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _orderService.createOrder(payload);
      await loadOrders(force: true);
      _isLoading = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Failed to create order';
    }
    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<bool> collectPayment(
    String orderId,
    double amount,
    String method, {
    String? notes,
  }) async {
    try {
      _selectedOrder = await _orderService.collectPayment(
        orderId,
        amount: amount,
        method: method,
        notes: notes,
      );
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
    }
    notifyListeners();
    return false;
  }

  Future<bool> securityCheck(String orderId, bool passed, String? notes) async {
    try {
      _selectedOrder = await _orderService.updateSecurityCheck(
        orderId,
        passed: passed,
        notes: notes,
      );
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
    }
    notifyListeners();
    return false;
  }

  Future<bool> updateLoadedQuantities(
    String orderId,
    List<OrderItemModel> items,
  ) async {
    try {
      _selectedOrder =
          await _orderService.updateLoadedQuantities(orderId, items);
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
    }
    notifyListeners();
    return false;
  }
}
