import 'package:flutter/foundation.dart';

import '../models/customer_model.dart';
import '../services/api_exception.dart';
import '../services/customer_service.dart';

class CustomerProvider extends ChangeNotifier {
  CustomerProvider({required CustomerService customerService})
      : _customerService = customerService;

  final CustomerService _customerService;

  List<CustomerModel> _customers = [];
  CustomerModel? _selectedCustomer;
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';

  List<CustomerModel> get customers => _customers;
  CustomerModel? get selectedCustomer => _selectedCustomer;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadCustomers({bool force = false}) async {
    if (_isLoading && !force) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _customers = await _customerService.getCustomers(
        search: _searchQuery.isEmpty ? null : _searchQuery,
      );
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Failed to load customers';
    }
    _isLoading = false;
    notifyListeners();
  }

  void setSearch(String query) {
    _searchQuery = query;
    loadCustomers(force: true);
  }

  Future<void> loadCustomer(String id) async {
    _isLoading = true;
    notifyListeners();
    try {
      _selectedCustomer = await _customerService.getCustomer(id);
    } on ApiException catch (e) {
      _error = e.message;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> saveCustomer(Map<String, dynamic> payload, {String? id}) async {
    try {
      if (id == null) {
        await _customerService.createCustomer(payload);
      } else {
        await _customerService.updateCustomer(id, payload);
      }
      await loadCustomers(force: true);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
    }
    notifyListeners();
    return false;
  }
}
