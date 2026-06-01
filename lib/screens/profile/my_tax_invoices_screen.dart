import 'package:flutter/material.dart';

import '../../models/admin_models.dart';
import '../../services/email_service.dart';
import '../../services/mock_data_service.dart';
import '../../utils/formatters.dart';

class MyTaxInvoicesScreen extends StatefulWidget {
  const MyTaxInvoicesScreen({super.key});

  @override
  State<MyTaxInvoicesScreen> createState() => _MyTaxInvoicesScreenState();
}

class _MyTaxInvoicesScreenState extends State<MyTaxInvoicesScreen> {
  List<TaxInvoiceModel> _invoices = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final mock = MockDataService.instance..init();
    await mock.simulateDelay();
    setState(() {
      _invoices = mock.taxInvoices;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tax Invoices')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _invoices.length,
              itemBuilder: (_, i) {
                final inv = _invoices[i];
                return Card(
                  child: ListTile(
                    title: Text(inv.invoiceNumber),
                    subtitle: Text('${inv.customerName} • Order ${inv.orderId}'),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(AppFormatters.currency(inv.amount)),
                        IconButton(
                          icon: const Icon(Icons.share),
                          onPressed: () => EmailService.shareReceipt(
                            subject: inv.invoiceNumber,
                            body:
                                'Tax invoice ${inv.invoiceNumber} for ${inv.customerName}',
                          ),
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
