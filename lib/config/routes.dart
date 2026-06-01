import 'package:flutter/material.dart';

import '../screens/admin/password_reset_requests_screen.dart';
import '../screens/admin/system_settings_screen.dart';
import '../screens/admin/user_management_screen.dart';
import '../screens/admin/vehicle_management_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/splash_screen.dart';
import '../screens/customers/customer_detail_screen.dart';
import '../screens/customers/customer_form_screen.dart';
import '../screens/home/main_navigation.dart';
import '../screens/inventory/product_detail_screen.dart';
import '../screens/inventory/product_form_screen.dart';
import '../screens/inventory/sales_rep_inventory_screen.dart';
import '../screens/on_demand/create_on_demand_sale_screen.dart';
import '../screens/on_demand/on_demand_orders_screen.dart';
import '../screens/orders/create_order_screen.dart';
import '../screens/orders/order_detail_screen.dart';
import '../screens/profile/change_password_screen.dart';
import '../screens/profile/my_tax_invoices_screen.dart';
import '../screens/profile/settings_screen.dart';
import '../screens/security/security_check_incomplete_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  static const String home = '/home';
  static const String orderDetail = '/orders/detail';
  static const String createOrder = '/orders/create';
  static const String productDetail = '/products/detail';
  static const String productForm = '/products/form';
  static const String customerDetail = '/customers/detail';
  static const String customerForm = '/customers/form';
  static const String settings = '/settings';
  static const String changePassword = '/change-password';
  static const String onDemandOrders = '/on-demand';
  static const String createOnDemandSale = '/on-demand/create';
  static const String salesRepInventory = '/sales-rep-inventory';
  static const String myTaxInvoices = '/my-tax-invoices';
  static const String userManagement = '/admin/users';
  static const String vehicleManagement = '/admin/vehicles';
  static const String systemSettings = '/admin/settings';
  static const String passwordResetRequests = '/admin/password-resets';
  static const String securityCheckIncomplete = '/security/incomplete';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case home:
        return MaterialPageRoute(builder: (_) => const MainNavigation());
      case orderDetail:
        final id = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => OrderDetailScreen(orderId: id),
        );
      case createOrder:
        return MaterialPageRoute(builder: (_) => const CreateOrderScreen());
      case productDetail:
        final id = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => ProductDetailScreen(productId: id),
        );
      case productForm:
        final productId = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => ProductFormScreen(productId: productId),
        );
      case customerDetail:
        final id = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => CustomerDetailScreen(customerId: id),
        );
      case customerForm:
        final customerId = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (_) => CustomerFormScreen(customerId: customerId),
        );
      case AppRoutes.settings:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());
      case changePassword:
        return MaterialPageRoute(builder: (_) => const ChangePasswordScreen());
      case onDemandOrders:
        return MaterialPageRoute(builder: (_) => const OnDemandOrdersScreen());
      case createOnDemandSale:
        return MaterialPageRoute(builder: (_) => const CreateOnDemandSaleScreen());
      case salesRepInventory:
        return MaterialPageRoute(builder: (_) => const SalesRepInventoryScreen());
      case myTaxInvoices:
        return MaterialPageRoute(builder: (_) => const MyTaxInvoicesScreen());
      case userManagement:
        return MaterialPageRoute(builder: (_) => const UserManagementScreen());
      case vehicleManagement:
        return MaterialPageRoute(builder: (_) => const VehicleManagementScreen());
      case systemSettings:
        return MaterialPageRoute(builder: (_) => const SystemSettingsScreen());
      case passwordResetRequests:
        return MaterialPageRoute(
          builder: (_) => const PasswordResetRequestsScreen(),
        );
      case securityCheckIncomplete:
        return MaterialPageRoute(
          builder: (_) => const SecurityCheckIncompleteScreen(),
        );
      default:
        return null;
    }
  }
}
