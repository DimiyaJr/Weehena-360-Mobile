import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/order_provider.dart';
import '../../utils/constants.dart' show OrderStatus, UserRoles;
import '../../widgets/common/empty_state.dart';
import '../../widgets/order_card.dart';

/// Orders pending security check — for Security Guard role.
class SecurityCheckIncompleteScreen extends StatefulWidget {
  const SecurityCheckIncompleteScreen({super.key});

  @override
  State<SecurityCheckIncompleteScreen> createState() =>
      _SecurityCheckIncompleteScreenState();
}

class _SecurityCheckIncompleteScreenState extends State<SecurityCheckIncompleteScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().loadOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    final orders = context
        .watch<OrderProvider>()
        .orders
        .where((o) =>
            o.status == OrderStatus.loaded ||
            o.status == OrderStatus.securityCheck)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Security Checks')),
      body: orders.isEmpty
          ? const EmptyState(
              icon: Icons.security,
              title: 'No orders awaiting security check',
            )
          : ListView.builder(
              itemCount: orders.length,
              itemBuilder: (_, i) {
                final o = orders[i];
                return OrderCard(
                  order: o,
                  userRole: UserRoles.securityGuard,
                  onTap: () {},
                  onSecurityCheck: () {},
                );
              },
            ),
    );
  }
}
