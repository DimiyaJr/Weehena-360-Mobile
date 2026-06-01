import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/report_provider.dart';
import '../../utils/role_permissions.dart';
import 'dashboard_widgets.dart';
import '../../utils/formatters.dart';
import '../../widgets/charts/revenue_chart.dart';
import '../../widgets/common/error_banner.dart';
import '../../widgets/common/kpi_card.dart';
import '../../widgets/common/status_chip.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _refreshController = RefreshController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await Future.wait([
      context.read<ReportProvider>().loadDashboard(),
      context.read<OrderProvider>().loadOrders(),
    ]);
  }

  Future<void> _onRefresh() async {
    await _load();
    _refreshController.refreshCompleted();
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final report = context.watch<ReportProvider>();
    final orders = context.watch<OrderProvider>();
    final user = context.watch<AuthProvider>().user;
    final role = user?.role ?? '';
    final stats = report.dashboardStats;
    final width = MediaQuery.sizeOf(context).width;
    final crossAxisCount = width > 600 ? 4 : 2;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          if (!context.watch<ReportProvider>().isLoading)
            IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: SmartRefresher(
        controller: _refreshController,
        onRefresh: _onRefresh,
        child: report.isLoading && stats == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (report.error != null)
                    ErrorBanner(message: report.error!),
                  if (user != null) ...[
                    WelcomeCard(user: user),
                    const SizedBox(height: 16),
                    QuickActionGrid(
                      actions: [
                        if (RolePermissions.canCreateOrders(role))
                          QuickAction(
                            icon: Icons.add_shopping_cart,
                            label: 'New Order',
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.createOrder,
                            ),
                          ),
                        if (RolePermissions.canManageProducts(role))
                          QuickAction(
                            icon: Icons.inventory,
                            label: 'Add Product',
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.productForm,
                            ),
                          ),
                        if (RolePermissions.canManageCustomers(role))
                          QuickAction(
                            icon: Icons.person_add,
                            label: 'New Customer',
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.customerForm,
                            ),
                          ),
                        if (RolePermissions.canAccessOnDemand(role))
                          QuickAction(
                            icon: Icons.point_of_sale,
                            label: 'On-Demand Sale',
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.createOnDemandSale,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (stats != null) ...[
                    GridView.count(
                      crossAxisCount: crossAxisCount,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.3,
                      children: [
                        KpiCard(
                          title: 'Total Products',
                          value: '${stats.totalProducts}',
                          icon: Icons.inventory_2,
                          color: AppTheme.primary,
                        ),
                        KpiCard(
                          title: 'Low Stock',
                          value: '${stats.lowStockItems}',
                          icon: Icons.warning_amber,
                          color: AppTheme.warning,
                        ),
                        KpiCard(
                          title: "Today's Orders",
                          value: '${stats.todaysOrders}',
                          icon: Icons.shopping_cart,
                          color: AppTheme.secondary,
                        ),
                        KpiCard(
                          title: "Today's Revenue",
                          value: AppFormatters.currency(stats.todaysRevenue),
                          icon: Icons.payments,
                          color: AppTheme.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Revenue (Last 7 Days)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: RevenueChart(data: stats.revenueTrend),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Orders',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      TextButton(
                        onPressed: () {},
                        child: const Text('View All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (orders.orders.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: Text('No recent orders')),
                      ),
                    )
                  else
                    ...orders.orders.take(5).map((order) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text(order.id),
                            subtitle: Text(order.customerName),
                            trailing: StatusChip(status: order.status),
                            onTap: () => Navigator.pushNamed(
                              context,
                              AppRoutes.orderDetail,
                              arguments: order.id,
                            ),
                          ),
                        )),
                ],
              ),
      ),
    );
  }
}
