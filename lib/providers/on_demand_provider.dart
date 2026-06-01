import 'package:flutter/foundation.dart';

import '../models/on_demand_order_model.dart';
import '../services/api_exception.dart';
import '../services/on_demand_service.dart';

class OnDemandProvider extends ChangeNotifier {
  OnDemandProvider({required OnDemandService service}) : _service = service;

  final OnDemandService _service;

  List<OnDemandOrderModel> _completed = [];
  List<OnDemandOrderModel> _ongoing = [];
  List<SalesRepAssignmentModel> _assignments = [];
  bool _loading = false;
  String? _error;

  List<OnDemandOrderModel> get completed => _completed;
  List<OnDemandOrderModel> get ongoing => _ongoing;
  List<SalesRepAssignmentModel> get assignments => _assignments;
  bool get isLoading => _loading;
  String? get error => _error;

  Future<void> loadAll() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _completed = await _service.getOrders(ongoing: false);
      _ongoing = await _service.getOrders(ongoing: true);
      _assignments = await _service.getAssignments();
    } on ApiException catch (e) {
      _error = e.message;
    }
    _loading = false;
    notifyListeners();
  }

  Future<bool> createSale(Map<String, dynamic> payload) async {
    try {
      await _service.createSale(payload);
      await loadAll();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
    }
    notifyListeners();
    return false;
  }

  Future<bool> collectPayment(String id, double amount, String method) async {
    try {
      await _service.collectPayment(id, amount, method);
      await loadAll();
      return true;
    } on ApiException catch (e) {
      _error = e.message;
    }
    notifyListeners();
    return false;
  }
}
