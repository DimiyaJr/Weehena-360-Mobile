import 'app_config.dart';

/// API endpoints configuration — mirrors Supabase / REST gateway.
class ApiConfig {
  ApiConfig._();

  static String get baseUrl => AppConfig.apiBaseUrl;

  static const String login = '/api/auth/login';
  static const String logout = '/api/auth/logout';
  static const String changePassword = '/api/auth/change-password';
  static const String forgotPassword = '/api/auth/forgot-password';

  static const String orders = '/api/orders';
  static const String products = '/api/products';
  static const String customers = '/api/customers';
  static const String onDemand = '/api/on-demand';
  static const String vehicles = '/api/vehicles';
  static const String users = '/api/users';
  static const String reportsSales = '/api/reports/sales';
  static const String reportsTopProducts = '/api/reports/top-products';
  static const String reportsLowStock = '/api/reports/low-stock';
  static const String reportsDayEnd = '/api/reports/day-end';
  static const String taxInvoices = '/api/reports/tax-invoices';
}
