import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/customer_provider.dart';
import '../../providers/on_demand_provider.dart';

class CreateOnDemandSaleScreen extends StatefulWidget {
  const CreateOnDemandSaleScreen({super.key});

  @override
  State<CreateOnDemandSaleScreen> createState() => _CreateOnDemandSaleScreenState();
}

class _CreateOnDemandSaleScreenState extends State<CreateOnDemandSaleScreen> {
  String? _customerId;
  String _customerName = 'Walk-in Customer';
  final List<Map<String, dynamic>> _items = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OnDemandProvider>().loadAll();
      context.read<CustomerProvider>().loadCustomers();
    });
  }

  Future<void> _submit() async {
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one product')),
      );
      return;
    }
    final ok = await context.read<OnDemandProvider>().createSale({
      'customer_id': _customerId,
      'customer_name': _customerName,
      'items': _items,
      'collected_amount': 0,
      'sales_rep_name': 'Demo Rep',
    });
    if (!mounted) return;
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final assignments = context.watch<OnDemandProvider>().assignments;
    final customers = context.watch<CustomerProvider>().customers;

    return Scaffold(
      appBar: AppBar(title: const Text('Create On-Demand Sale')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButtonFormField<String?>(
            value: _customerId,
            decoration: const InputDecoration(labelText: 'Customer (optional)'),
            items: [
              const DropdownMenuItem(value: null, child: Text('Walk-in')),
              ...customers.map(
                (c) => DropdownMenuItem(value: c.id, child: Text(c.name)),
              ),
            ],
            onChanged: (id) {
              setState(() {
                _customerId = id;
                if (id != null) {
                  _customerName = customers.firstWhere((c) => c.id == id).name;
                } else {
                  _customerName = 'Walk-in Customer';
                }
              });
            },
          ),
          const SizedBox(height: 16),
          Text('From My Stock', style: Theme.of(context).textTheme.titleMedium),
          ...assignments.map((a) => ListTile(
                title: Text(a.productName),
                subtitle: Text('${a.remainingQuantity} ${a.unit} left'),
                trailing: IconButton(
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () {
                    setState(() {
                      _items.add({
                        'product_id': a.productId,
                        'product_name': a.productName,
                        'quantity': 1,
                        'unit_price': 100.0,
                      });
                    });
                  },
                ),
              )),
          if (_items.isNotEmpty) ...[
            const Divider(),
            ..._items.map((i) => ListTile(
                  title: Text(i['product_name'] as String),
                  subtitle: Text('Qty: ${i['quantity']}'),
                )),
          ],
          const SizedBox(height: 24),
          ElevatedButton(onPressed: _submit, child: const Text('Create Sale')),
        ],
      ),
    );
  }
}
