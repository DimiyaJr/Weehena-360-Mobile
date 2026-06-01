import 'constants.dart';

/// Role-based UI and action permissions.
class RolePermissions {
  RolePermissions._();

  static bool isAdmin(String role) =>
      role == UserRoles.admin || role == UserRoles.superAdmin;

  static bool canManageUsers(String role) => role == UserRoles.superAdmin;

  static bool canManageSystemSettings(String role) =>
      role == UserRoles.superAdmin || role == UserRoles.admin;

  static bool canManageProducts(String role) =>
      isAdmin(role) || role == UserRoles.orderManager;

  static bool canManageCustomers(String role) =>
      isAdmin(role) ||
      role == UserRoles.salesRep ||
      role == UserRoles.financeAdmin;

  static bool canCreateOrders(String role) =>
      isAdmin(role) ||
      role == UserRoles.salesRep ||
      role == UserRoles.orderManager;

  static bool canCollectPayment(String role) =>
      isAdmin(role) ||
      role == UserRoles.financeAdmin ||
      role == UserRoles.salesRep;

  static bool canPerformSecurityCheck(String role) =>
      role == UserRoles.securityGuard || isAdmin(role);

  static bool canBypassSecurity(String role) => isAdmin(role);

  static bool canManageLoadedQuantity(String role) =>
      role == UserRoles.orderManager || isAdmin(role);

  static bool canSetFinalDeliveryWeight(String role) =>
      role == UserRoles.salesRep || isAdmin(role);

  static bool canConfigurePaymentLimits(String role) =>
      isAdmin(role) || role == UserRoles.financeAdmin;

  static bool canViewReports(String role) =>
      role != UserRoles.securityGuard;

  static bool canExportReports(String role) =>
      isAdmin(role) || role == UserRoles.financeAdmin;

  static bool canAccessOnDemand(String role) => role == UserRoles.salesRep || isAdmin(role);

  static bool canAccessMasterInventory(String role) => role != UserRoles.salesRep;

  static bool canAccessSalesRepInventory(String role) =>
      role == UserRoles.salesRep || isAdmin(role);

  static bool canTransferOrders(String role) =>
      role == UserRoles.salesRep || isAdmin(role);

  static bool canViewTaxInvoices(String role) =>
      role == UserRoles.salesRep || isAdmin(role) || role == UserRoles.financeAdmin;

  static bool canViewFinanceOnly(String role) => role == UserRoles.financeAdmin;

  static List<String> allowedStatusesForRole(String role, String currentStatus) {
    switch (role) {
      case UserRoles.superAdmin:
      case UserRoles.admin:
        return OrderStatus.all;
      case UserRoles.orderManager:
        return [
          OrderStatus.confirmed,
          OrderStatus.loading,
          OrderStatus.loaded,
        ];
      case UserRoles.securityGuard:
        return [OrderStatus.securityCheck, OrderStatus.inTransit];
      case UserRoles.salesRep:
        return [
          OrderStatus.pending,
          OrderStatus.confirmed,
          OrderStatus.inTransit,
          OrderStatus.delivered,
          OrderStatus.transferred,
        ];
      case UserRoles.financeAdmin:
        return [OrderStatus.confirmed, OrderStatus.delivered];
      default:
        return [];
    }
  }
}
