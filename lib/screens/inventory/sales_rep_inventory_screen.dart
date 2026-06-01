import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/on_demand_provider.dart';
import '../on_demand/create_on_demand_sale_screen.dart';

class SalesRepInventoryScreen extends StatefulWidget {
  const SalesRepInventoryScreen({super.key});

  @override
  State<SalesRepInventoryScreen> createState() => _SalesRepInventoryScreenState();
}

class _SalesRepInventoryScreenState extends State<SalesRepInventoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OnDemandProvider>().loadAll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final assignments = context.watch<OnDemandProvider>().assignments;

    return Scaffold(
      appBar: AppBar(title: const Text('My Inventory')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateOnDemandSaleScreen()),
        ),
        icon: const Icon(Icons.point_of_sale),
        label: const Text('On-Demand Sale'),
      ),
      body: assignments.isEmpty
          ? const Center(child: Text('No stock assigned'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: assignments.length,
              itemBuilder: (_, i) {
                final a = assignments[i];
                final pct = a.assignedQuantity > 0
                    ? a.remainingQuantity / a.assignedQuantity
                    : 0.0;
                return Card(
                  child: ListTile(
                    title: Text(a.productName),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Remaining: ${a.remainingQuantity} ${a.unit}'),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(value: pct.clamp(0, 1)),
                      ],
                    ),
                    trailing: OutlinedButton(
                      onPressed: () {},
                      child: const Text('Return'),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
