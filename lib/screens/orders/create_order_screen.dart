import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/customer_provider.dart';
import '../../providers/inventory_provider.dart';
import '../../providers/order_provider.dart';
class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _customerId;
  String? _customerName;
  final _vehicleController = TextEditingController();
  final _addressController = TextEditingController();
  final List<_LineItem> _items = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CustomerProvider>().loadCustomers();
      context.read<InventoryProvider>().loadProducts();
    });
  }

  @override
  void dispose() {
    _vehicleController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _customerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select a customer')),
      );
      return;
    }
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one item')),
      );
      return;
    }

    final payload = {
      'customer_id': _customerId,
      'customer_name': _customerName,
      'vehicle_number': _vehicleController.text.trim(),
      'delivery_address': _addressController.text.trim(),
      'items': _items
          .map((i) => {
                'product_id': i.productId,
                'product_name': i.productName,
                'quantity': i.quantity,
                'unit_price': i.unitPrice,
              })
          .toList(),
    };

    final ok = await context.read<OrderProvider>().createOrder(payload);
    if (!mounted) return;
    if (ok) Navigator.pop(context);
  }

  void _addItem() {
    final products = context.read<InventoryProvider>().products;
    if (products.isEmpty) return;

    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => ListView.builder(
        itemCount: products.length,
        itemBuilder: (_, i) {
          final p = products[i];
          return ListTile(
            title: Text(p.name),
            subtitle: Text('₹ ${p.basePrice}/${p.unit}'),
            onTap: () {
              setState(() {
                _items.add(_LineItem(
                  productId: p.id,
                  productName: p.name,
                  unitPrice: p.basePrice,
                  quantity: 1,
                ));
              });
              Navigator.pop(ctx);
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final customers = context.watch<CustomerProvider>().customers;
    final loading = context.watch<OrderProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('New Order')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String>(
              value: _customerId,
              decoration: const InputDecoration(labelText: 'Customer *'),
              items: customers
                  .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                  .toList(),
              onChanged: (id) {
                final c = customers.firstWhere((x) => x.id == id);
                setState(() {
                  _customerId = id;
                  _customerName = c.name;
                });
              },
              validator: (v) => v == null ? 'Select customer' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _vehicleController,
              decoration: const InputDecoration(labelText: 'Vehicle Number'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(labelText: 'Delivery Address'),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Items', style: Theme.of(context).textTheme.titleMedium),
                TextButton.icon(
                  onPressed: _addItem,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Item'),
                ),
              ],
            ),
            ..._items.asMap().entries.map((e) {
              final item = e.value;
              return Card(
                child: ListTile(
                  title: Text(item.productName),
                  subtitle: TextField(
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Quantity'),
                    controller: TextEditingController(text: '${item.quantity}'),
                    onChanged: (v) {
                      item.quantity = double.tryParse(v) ?? 1;
                    },
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => setState(() => _items.removeAt(e.key)),
                  ),
                ),
              );
            }),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: loading ? null : _submit,
              child: loading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Create Order'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LineItem {
  _LineItem({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
  });

  final String productId;
  final String productName;
  final double unitPrice;
  double quantity;
}
