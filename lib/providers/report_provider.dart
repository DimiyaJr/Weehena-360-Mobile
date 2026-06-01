import 'package:flutter/foundation.dart';

import '../models/dashboard_stats.dart';
import '../models/product_model.dart';
import '../models/report_models.dart';
import '../services/api_exception.dart';
import '../services/report_service.dart';

class ReportProvider extends ChangeNotifier {
  ReportProvider({required ReportService reportService})
      : _reportService = reportService;

  final ReportService _reportService;

  DashboardStats? _dashboardStats;
  List<SalesReportRow> _salesReport = [];
  List<TopProductReport> _topProducts = [];
  List<ProductModel> _lowStock = [];
  DayEndReport? _dayEndReport;
  bool _isLoading = false;
  String? _error;

  DashboardStats? get dashboardStats => _dashboardStats;
  List<SalesReportRow> get salesReport => _salesReport;
  List<TopProductReport> get topProducts => _topProducts;
  List<ProductModel> get lowStock => _lowStock;
  DayEndReport? get dayEndReport => _dayEndReport;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _dashboardStats = await _reportService.getDashboardStats();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Failed to load dashboard';
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadSalesReport(DateTime from, DateTime to) async {
    _isLoading = true;
    notifyListeners();
    try {
      _salesReport = await _reportService.getSalesReport(from, to);
    } on ApiException catch (e) {
      _error = e.message;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadTopProducts() async {
    _isLoading = true;
    notifyListeners();
    try {
      _topProducts = await _reportService.getTopProducts();
    } on ApiException catch (e) {
      _error = e.message;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadLowStock() async {
    _isLoading = true;
    notifyListeners();
    try {
      _lowStock = await _reportService.getLowStockReport();
    } on ApiException catch (e) {
      _error = e.message;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadDayEndReport() async {
    _isLoading = true;
    notifyListeners();
    try {
      _dayEndReport = await _reportService.getDayEndReport();
    } on ApiException catch (e) {
      _error = e.message;
    }
    _isLoading = false;
    notifyListeners();
  }
}
