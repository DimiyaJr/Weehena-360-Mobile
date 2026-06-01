import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/theme.dart';
import '../../models/order_item_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/role_permissions.dart';
import '../../widgets/common/loading_overlay.dart';
import '../../widgets/common/status_chip.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().loadOrderDetail(widget.orderId);
    });
  }

  Future<void> _updateStatus(String? status) async {
    if (status == null) return;
    final ok = await context
        .read<OrderProvider>()
        .updateStatus(widget.orderId, status);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(ok ? 'Status updated' : 'Failed to update status'),
        backgroundColor: ok ? AppTheme.success : AppTheme.error,
      ),
    );
  }

  Future<void> _collectPayment() async {
    final order = context.read<OrderProvider>().selectedOrder;
    if (order == null) return;
    final amountController = TextEditingController(
      text: order.balanceDue.toStringAsFixed(0),
    );
    String method = 'Cash';

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Collect Payment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: method,
              items: ['Cash', 'UPI', 'Card', 'Cheque']
                  .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                  .toList(),
              onChanged: (v) => method = v ?? 'Cash',
              decoration: const InputDecoration(labelText: 'Method'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Collect')),
        ],
      ),
    );

    if (result != true || !mounted) return;
    final amount = double.tryParse(amountController.text) ?? 0;
    await context.read<OrderProvider>().collectPayment(
      widget.orderId,
      amount,
      method,
    );
  }

  Future<void> _securityCheck() async {
    final notesController = TextEditingController();
    final passed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Security Check'),
        content: TextField(
          controller: notesController,
          decoration: const InputDecoration(labelText: 'Notes (optional)'),
          maxLines: 3,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Fail')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Pass')),
        ],
      ),
    );
    if (passed == null || !mounted) return;
    await context.read<OrderProvider>().securityCheck(
      widget.orderId,
      passed,
      notesController.text.isEmpty ? null : notesController.text,
    );
    await context.read<OrderProvider>().loadOrderDetail(widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();
    final role = context.watch<AuthProvider>().user?.role ?? '';
    final order = provider.selectedOrder;

    return Scaffold(
      appBar: AppBar(title: Text(order?.id ?? 'Order Details')),
      body: LoadingOverlay(
        isLoading: provider.isLoading && order == null,
        child: order == null
            ? Center(child: Text(provider.error ?? 'Order not found'))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          order.customerName,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      StatusChip(status: order.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _Section(
                    title: 'Customer',
                    children: [
                      _InfoRow('Customer', order.customerName),
                      if (order.vehicleNumber != null)
                        _InfoRow('Vehicle', order.vehicleNumber!),
                      if (order.deliveryAddress != null)
                        _InfoRow('Delivery', order.deliveryAddress!),
                    ],
                  ),
                  _Section(
                    title: 'Items',
                    children: order.items
                        .map((item) => _OrderItemTile(
                              item: item,
                              role: role,
                              onUpdateLoaded: RolePermissions.canManageLoadedQuantity(role)
                                  ? (qty) => _saveLoaded(item, qty)
                                  : null,
                            ))
                        .toList(),
                  ),
                  _Section(
                    title: 'Payment',
                    children: [
                      _InfoRow('Status', order.paymentStatus),
                      _InfoRow('Total', AppFormatters.currency(order.totalAmount)),
                      _InfoRow('Paid', AppFormatters.currency(order.paidAmount)),
                      _InfoRow('Balance', AppFormatters.currency(order.balanceDue)),
                      ...order.payments.map(
                        (p) => ListTile(
                          dense: true,
                          title: Text(AppFormatters.currency(p.amount)),
                          subtitle: Text('${p.method} • ${AppFormatters.dateTime(p.paidAt)}'),
                        ),
                      ),
                    ],
                  ),
                  if (RolePermissions.canCollectPayment(role) &&
                      order.balanceDue > 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: OutlinedButton.icon(
                        onPressed: _collectPayment,
                        icon: const Icon(Icons.payment),
                        label: const Text('Collect Payment'),
                      ),
                    ),
                  if (RolePermissions.canPerformSecurityCheck(role))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: OutlinedButton.icon(
                        onPressed: _securityCheck,
                        icon: const Icon(Icons.security),
                        label: Text(
                          order.securityChecked
                              ? 'Security Passed'
                              : 'Perform Security Check',
                        ),
                      ),
                    ),
                  if (RolePermissions.allowedStatusesForRole(role, order.status).isNotEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('Update Status',
                                style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: order.status,
                              items: [
                                ...RolePermissions.allowedStatusesForRole(
                                  role,
                                  order.status,
                                ),
                                order.status,
                              ].toSet().map((s) => DropdownMenuItem(
                                    value: s,
                                    child: Text(s),
                                  )).toList(),
                              onChanged: _updateStatus,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Future<void> _saveLoaded(OrderItemModel item, double qty) async {
    final order = context.read<OrderProvider>().selectedOrder;
    if (order == null) return;
    final items = order.items.map((i) {
      if (i.id == item.id) return i.copyWith(loadedQuantity: qty);
      return i;
    }).toList();
    await context.read<OrderProvider>().updateLoadedQuantities(widget.orderId, items);
    await context.read<OrderProvider>().loadOrderDetail(widget.orderId);
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: TextStyle(color: Colors.grey.shade600)),
          ),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}

class _OrderItemTile extends StatelessWidget {
  const _OrderItemTile({
    required this.item,
    required this.role,
    this.onUpdateLoaded,
  });

  final OrderItemModel item;
  final String role;
  final void Function(double)? onUpdateLoaded;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(item.productName),
      subtitle: Text(
        'Qty: ${item.quantity} ${item.unit} @ ${AppFormatters.currency(item.unitPrice)}',
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(AppFormatters.currency(item.lineTotal),
              style: const TextStyle(fontWeight: FontWeight.w600)),
          if (item.loadedQuantity != null)
            Text('Loaded: ${item.loadedQuantity}', style: const TextStyle(fontSize: 11)),
        ],
      ),
      onTap: onUpdateLoaded != null
          ? () async {
              final c = TextEditingController(
                text: (item.loadedQuantity ?? item.quantity).toString(),
              );
              final qty = await showDialog<double>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Loaded Quantity'),
                  content: TextField(
                    controller: c,
                    keyboardType: TextInputType.number,
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                    ElevatedButton(
                      onPressed: () =>
                          Navigator.pop(ctx, double.tryParse(c.text)),
                      child: const Text('Save'),
                    ),
                  ],
                ),
              );
              if (qty != null) onUpdateLoaded!(qty);
            }
          : null,
    );
  }
}
