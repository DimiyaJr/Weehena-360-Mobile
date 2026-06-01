import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/customer_provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/role_permissions.dart';
import '../../widgets/common/loading_overlay.dart';
import '../../widgets/common/status_chip.dart';

class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen({super.key, required this.customerId});

  final String customerId;

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<CustomerProvider>().loadCustomer(widget.customerId);
      await context.read<OrderProvider>().loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final customerProvider = context.watch<CustomerProvider>();
    final orderProvider = context.watch<OrderProvider>();
    final role = context.watch<AuthProvider>().user?.role ?? '';
    final customer = customerProvider.selectedCustomer;
    final orders = orderProvider.orders
        .where((o) => o.customerId == widget.customerId)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(customer?.name ?? 'Customer'),
        actions: [
          if (RolePermissions.canManageCustomers(role) && customer != null)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.customerForm,
                arguments: customer.id,
              ),
            ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: customerProvider.isLoading && customer == null,
        child: customer == null
            ? const Center(child: Text('Customer not found'))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(customer.name,
                              style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 8),
                          _Row(Icons.phone, customer.phone),
                          if (customer.email != null)
                            _Row(Icons.email, customer.email!),
                          if (customer.address != null)
                            _Row(Icons.location_on, customer.address!),
                          if (customer.paymentLimit != null &&
                              RolePermissions.canConfigurePaymentLimits(role))
                            _Row(
                              Icons.account_balance_wallet,
                              'Limit: ${AppFormatters.currency(customer.paymentLimit!)}',
                            ),
                          if (customer.outstandingBalance > 0)
                            _Row(
                              Icons.warning_amber,
                              'Outstanding: ${AppFormatters.currency(customer.outstandingBalance)}',
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Order History',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (orders.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: Text('No orders yet')),
                      ),
                    )
                  else
                    ...orders.map(
                      (o) => Card(
                        child: ListTile(
                          title: Text(o.id),
                          subtitle: Text(AppFormatters.dateTime(o.createdAt)),
                          trailing: StatusChip(status: o.status),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
