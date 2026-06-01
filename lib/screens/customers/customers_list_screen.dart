import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../config/routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/customer_provider.dart';
import '../../utils/role_permissions.dart';
import '../../widgets/common/empty_state.dart';

class CustomersListScreen extends StatefulWidget {
  const CustomersListScreen({super.key});

  @override
  State<CustomersListScreen> createState() => _CustomersListScreenState();
}

class _CustomersListScreenState extends State<CustomersListScreen> {
  final _refreshController = RefreshController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CustomerProvider>().loadCustomers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomerProvider>();
    final role = context.watch<AuthProvider>().user?.role ?? '';
    final canEdit = RolePermissions.canManageCustomers(role);

    return Scaffold(
      appBar: AppBar(title: const Text('Customers')),
      floatingActionButton: canEdit
          ? FloatingActionButton(
              onPressed: () =>
                  Navigator.pushNamed(context, AppRoutes.customerForm),
              child: const Icon(Icons.person_add),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search customers...',
                prefixIcon: Icon(Icons.search),
              ),
              onSubmitted: provider.setSearch,
            ),
          ),
          Expanded(
            child: SmartRefresher(
              controller: _refreshController,
              onRefresh: () async {
                await provider.loadCustomers(force: true);
                _refreshController.refreshCompleted();
              },
              child: provider.isLoading && provider.customers.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : provider.customers.isEmpty
                      ? const EmptyState(
                          icon: Icons.people,
                          title: 'No customers found',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: provider.customers.length,
                          itemBuilder: (_, i) {
                            final c = provider.customers[i];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: CircleAvatar(
                                  child: Text(c.name[0].toUpperCase()),
                                ),
                                title: Text(c.name),
                                subtitle: Text(c.phone),
                                trailing: Text('${c.totalOrders} orders'),
                                onTap: () => Navigator.pushNamed(
                                  context,
                                  AppRoutes.customerDetail,
                                  arguments: c.id,
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ),
        ],
      ),
    );
  }
}
