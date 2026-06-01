import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/on_demand_provider.dart';

class OnDemandPaymentScreen extends StatefulWidget {
  const OnDemandPaymentScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<OnDemandPaymentScreen> createState() => _OnDemandPaymentScreenState();
}

class _OnDemandPaymentScreenState extends State<OnDemandPaymentScreen> {
  final _amountController = TextEditingController();
  String _method = 'Cash';

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final amount = double.tryParse(_amountController.text) ?? 0;
    if (amount <= 0) return;
    final ok = await context
        .read<OnDemandProvider>()
        .collectPayment(widget.orderId, amount, _method);
    if (!mounted) return;
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Collect Payment')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _method,
              items: ['Cash', 'UPI', 'Card', 'Cheque']
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (v) => setState(() => _method = v ?? 'Cash'),
              decoration: const InputDecoration(labelText: 'Method'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: _pay, child: const Text('Record Payment')),
          ],
        ),
      ),
    );
  }
}
