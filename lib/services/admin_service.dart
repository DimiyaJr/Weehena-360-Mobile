import '../config/app_config.dart';
import '../config/api_config.dart';
import '../models/admin_models.dart';
import '../models/vehicle_model.dart';
import 'api_service.dart';
import 'mock_data_service.dart';

class AdminService {
  AdminService({required ApiService api}) : _api = api;

  final ApiService _api;
  final _mock = MockDataService.instance;

  Future<List<AdminUserModel>> getUsers() async {
    if (AppConfig.useMockData) {
      _mock.init();
      await _mock.simulateDelay();
      return _mock.adminUsers;
    }
    final data = await _api.get(ApiConfig.users);
    final list = (data is Map ? data['data'] : data) as List<dynamic>;
    return list
        .map((e) => AdminUserModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<VehicleModel>> getVehicles() async {
    if (AppConfig.useMockData) {
      _mock.init();
      await _mock.simulateDelay();
      return _mock.vehicles;
    }
    final data = await _api.get(ApiConfig.vehicles);
    final list = (data is Map ? data['data'] : data) as List<dynamic>;
    return list
        .map((e) => VehicleModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<PasswordResetRequestModel>> getPasswordResetRequests() async {
    if (AppConfig.useMockData) {
      _mock.init();
      await _mock.simulateDelay();
      return _mock.passwordResetRequests;
    }
    final data = await _api.get('${ApiConfig.users}/password-reset-requests');
    final list = data is List ? data : (data['data'] as List);
    return list
        .map((e) => PasswordResetRequestModel(
              id: e['id'],
              username: e['username'],
              email: e['email'],
              requestedAt: DateTime.parse(e['requested_at']),
              status: e['status'] ?? 'Pending',
            ))
        .toList();
  }

  Future<List<TaxInvoiceModel>> getTaxInvoices() async {
    if (AppConfig.useMockData) {
      _mock.init();
      await _mock.simulateDelay();
      return _mock.taxInvoices;
    }
    final data = await _api.get(ApiConfig.taxInvoices);
    final list = (data is Map ? data['data'] : data) as List<dynamic>;
    return list
        .map((e) => TaxInvoiceModel(
              id: e['id'],
              invoiceNumber: e['invoice_number'],
              customerName: e['customer_name'],
              orderId: e['order_id'],
              amount: (e['amount'] as num).toDouble(),
              vatAmount: (e['vat_amount'] as num).toDouble(),
              issuedAt: DateTime.parse(e['issued_at']),
            ))
        .toList();
  }
}
