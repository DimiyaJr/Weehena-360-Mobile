import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../models/order_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/constants.dart';
import '../../utils/role_permissions.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/offline_banner.dart';
import '../../widgets/order_card.dart';
import 'create_order_screen.dart';
/// Tabbed orders list: Active, Completed, Transferred (sales rep).
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().loadOrders();
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<OrderModel> _filter(List<OrderModel> orders, int tabIndex) {
    switch (tabIndex) {
      case 0:
        return orders.where((o) => OrderStatus.active.contains(o.status)).toList();
      case 1:
        return orders.where((o) => o.status == OrderStatus.delivered).toList();
      case 2:
        return orders.where((o) => o.status == OrderStatus.transferred).toList();
      default:
        return orders;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();
    final role = context.watch<AuthProvider>().user?.role ?? '';
    final canCreate = RolePermissions.canCreateOrders(role);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Active'),
            Tab(text: 'Completed'),
            Tab(text: 'Transferred'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => provider.loadOrders(force: true),
          ),
        ],
      ),
      floatingActionButton: canCreate
          ? FloatingActionButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateOrderScreen()),
              ),
              child: const Icon(Icons.add),
            )
          : null,
      body: Column(
        children: [
          const OfflineBanner(),
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search order, customer, vehicle...',
                prefixIcon: Icon(Icons.search),
              ),
              onSubmitted: provider.setSearchQuery,
            ),
          ),
          Expanded(
            child: provider.isLoading && provider.orders.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabs,
                    children: List.generate(3, (tab) {
                      final list = _filter(provider.orders, tab);
                      if (list.isEmpty) {
                        return const EmptyState(
                          icon: Icons.receipt_long,
                          title: 'No orders in this tab',
                        );
                      }
                      return ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (_, i) {
                          final order = list[i];
                          return OrderCard(
                            order: order,
                            userRole: role,
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.orderDetail,
                              arguments: order.id,
                            ),
                            onPayment: order.balanceDue > 0
                                ? () => Navigator.pushNamed(
                                      context,
                                      AppRoutes.orderDetail,
                                      arguments: order.id,
                                    )
                                : null,
                            onSecurityCheck:
                                RolePermissions.canPerformSecurityCheck(role)
                                    ? () => Navigator.pushNamed(
                                          context,
                                          AppRoutes.orderDetail,
                                          arguments: order.id,
                                        )
                                    : null,
                            onTransfer:
                                RolePermissions.canTransferOrders(role)
                                    ? () {}
                                    : null,
                          );
                        },
                      );
                    }),
                  ),
          ),
        ],
      ),
    );
  }
}
