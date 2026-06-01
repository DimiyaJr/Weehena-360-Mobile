import '../config/app_config.dart';
import '../models/dashboard_stats.dart';
import '../models/product_model.dart';
import '../models/report_models.dart';
import '../utils/constants.dart';
import 'api_service.dart';
import 'mock_data_service.dart';

class ReportService {
  ReportService({required ApiService api}) : _api = api;

  final ApiService _api;
  final _mock = MockDataService.instance;

  Future<DashboardStats> getDashboardStats() async {
    if (AppConfig.useMockData) {
      _mock.init();
      await _mock.simulateDelay();
      return _mock.getDashboardStats();
    }

    final data = await _api.get('/api/dashboard', cacheKey: 'dashboard');
    return DashboardStats.fromJson(data as Map<String, dynamic>);
  }

  Future<List<SalesReportRow>> getSalesReport(
    DateTime from,
    DateTime to,
  ) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      return _mock.getSalesReport(from, to);
    }

    final data = await _api.get('/api/reports/sales', query: {
      'from': from.toIso8601String(),
      'to': to.toIso8601String(),
    });
    final list = (data is Map ? data['data'] : data) as List<dynamic>;
    return list
        .map((e) => SalesReportRow.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<TopProductReport>> getTopProducts() async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      return _mock.getTopProducts();
    }

    final data = await _api.get('/api/reports/top-products');
    final list = (data is Map ? data['data'] : data) as List<dynamic>;
    return list
        .map((e) => TopProductReport.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<ProductModel>> getLowStockReport() async {
    if (AppConfig.useMockData) {
      _mock.init();
      await _mock.simulateDelay();
      return _mock.products
          .where((p) => p.stockLevel != StockLevel.good)
          .toList();
    }

    final data = await _api.get('/api/reports/low-stock');
    final list = (data is Map ? data['data'] : data) as List<dynamic>;
    return list
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<DayEndReport> getDayEndReport() async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      return _mock.getDayEndReport();
    }

    final data = await _api.get('/api/reports/day-end');
    return DayEndReport.fromJson(data as Map<String, dynamic>);
  }
}
