import '../config/api_config.dart';
import 'api_service.dart';
import 'auth_service.dart';
import 'customer_service.dart';
import 'inventory_service.dart';
import 'on_demand_service.dart';
import 'order_service.dart';
import 'storage_service.dart';

/// Facade over REST/Supabase API services used by providers.
class SupabaseService {
  SupabaseService({
    required ApiService api,
    required StorageService storage,
  })  : auth = AuthService(api: api, storage: storage),
        orders = OrderService(api: api),
        products = InventoryService(api: api),
        customers = CustomerService(api: api),
        onDemand = OnDemandService(api: api);

  final AuthService auth;
  final OrderService orders;
  final InventoryService products;
  final CustomerService customers;
  final OnDemandService onDemand;

  static String get baseUrl => ApiConfig.baseUrl;
}
