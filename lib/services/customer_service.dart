import '../config/app_config.dart';
import '../models/customer_model.dart';
import 'api_service.dart';
import 'mock_data_service.dart';

class CustomerService {
  CustomerService({required ApiService api}) : _api = api;

  final ApiService _api;
  final _mock = MockDataService.instance;

  Future<List<CustomerModel>> getCustomers({String? search}) async {
    if (AppConfig.useMockData) {
      _mock.init();
      await _mock.simulateDelay();
      var list = _mock.customers;
      if (search != null && search.isNotEmpty) {
        final q = search.toLowerCase();
        list = list
            .where((c) =>
                c.name.toLowerCase().contains(q) ||
                c.phone.contains(q) ||
                (c.email?.toLowerCase().contains(q) ?? false))
            .toList();
      }
      return list;
    }

    final query = search != null ? {'search': search} : null;
    final data = await _api.get(
      '/api/customers',
      query: query,
      cacheKey: 'customers',
    );
    final list = (data is Map ? data['data'] : data) as List<dynamic>;
    return list
        .map((e) => CustomerModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<CustomerModel> getCustomer(String id) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      return _mock.customers.firstWhere((c) => c.id == id);
    }

    final data =
        await _api.get('/api/customers/$id', cacheKey: 'customer_$id');
    return CustomerModel.fromJson(data as Map<String, dynamic>);
  }

  Future<CustomerModel> createCustomer(Map<String, dynamic> payload) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      final customer = CustomerModel.fromJson({
        'id': 'c${_mock.customers.length + 1}',
        ...payload,
      });
      _mock.addCustomer(customer);
      return customer;
    }

    final data = await _api.post('/api/customers', body: payload);
    return CustomerModel.fromJson(data as Map<String, dynamic>);
  }

  Future<CustomerModel> updateCustomer(
    String id,
    Map<String, dynamic> payload,
  ) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      final idx = _mock.customerIndex(id);
      final existing = _mock.customers[idx];
      final updated = existing.copyWith(
        name: payload['name'] as String?,
        phone: payload['phone'] as String?,
        email: payload['email'] as String?,
        address: payload['address'] as String?,
        paymentLimit: (payload['payment_limit'] as num?)?.toDouble(),
      );
      _mock.setCustomer(idx, updated);
      return updated;
    }

    final data = await _api.put('/api/customers/$id', body: payload);
    return CustomerModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteCustomer(String id) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      _mock.removeCustomer(id);
      return;
    }
    await _api.delete('/api/customers/$id');
  }
}
