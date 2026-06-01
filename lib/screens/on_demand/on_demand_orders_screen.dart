import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/on_demand_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/common/empty_state.dart';
import 'create_on_demand_sale_screen.dart';
import 'on_demand_payment_screen.dart';

class OnDemandOrdersScreen extends StatefulWidget {
  const OnDemandOrdersScreen({super.key});

  @override
  State<OnDemandOrdersScreen> createState() => _OnDemandOrdersScreenState();
}

class _OnDemandOrdersScreenState extends State<OnDemandOrdersScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OnDemandProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OnDemandProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('On-Demand Sales'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CreateOnDemandSaleScreen()),
            ),
          ),
        ],
      ),
      body: p.isLoading
          ? const Center(child: CircularProgressIndicator())
          : p.completed.isEmpty
              ? const EmptyState(
                  icon: Icons.point_of_sale,
                  title: 'No completed on-demand sales',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: p.completed.length,
                  itemBuilder: (_, i) {
                    final o = p.completed[i];
                    return Card(
                      child: ListTile(
                        title: Text(o.receiptNumber),
                        subtitle: Text('${o.customerName}\n${AppFormatters.dateTime(o.createdAt)}'),
                        isThreeLine: true,
                        trailing: Text(
                          AppFormatters.currency(o.totalAmount),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const OngoingOnDemandOrdersScreen()),
        ),
        icon: const Icon(Icons.pending_actions),
        label: Text('Ongoing (${p.ongoing.length})'),
      ),
    );
  }
}

class OngoingOnDemandOrdersScreen extends StatelessWidget {
  const OngoingOnDemandOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OnDemandProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Ongoing On-Demand')),
      body: p.ongoing.isEmpty
          ? const EmptyState(icon: Icons.check_circle, title: 'All payments collected')
          : ListView.builder(
              itemCount: p.ongoing.length,
              itemBuilder: (_, i) {
                final o = p.ongoing[i];
                final progress = o.totalAmount > 0
                    ? o.collectedAmount / o.totalAmount
                    : 0.0;
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(o.receiptNumber, style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text(o.customerName),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(value: progress.clamp(0, 1)),
                        const SizedBox(height: 8),
                        Text(
                          'Remaining: ${AppFormatters.currency(o.remainingBalance)}',
                          style: const TextStyle(color: Colors.orange),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => OnDemandPaymentScreen(orderId: o.id),
                            ),
                          ),
                          child: const Text('Collect Payment'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
