import 'package:flutter/material.dart';

import '../config/theme.dart';
import '../models/order_model.dart';
import '../utils/formatters.dart';
import '../utils/role_permissions.dart';
import 'status_badge.dart';

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    required this.userRole,
    required this.onTap,
    this.onStatusUpdate,
    this.onPayment,
    this.onTransfer,
    this.onSecurityCheck,
  });

  final OrderModel order;
  final String userRole;
  final VoidCallback onTap;
  final VoidCallback? onStatusUpdate;
  final VoidCallback? onPayment;
  final VoidCallback? onTransfer;
  final VoidCallback? onSecurityCheck;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Order ${order.displayId}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  StatusBadge(status: order.status),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.business, size: 16, color: Colors.grey.shade500),
                  const SizedBox(width: 8),
                  Expanded(child: Text(order.customerName)),
                ],
              ),
              if (order.assignedTo != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.person_outline, size: 16, color: Colors.grey.shade500),
                    const SizedBox(width: 8),
                    Text(order.assignedTo!, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ],
              if (order.vehicleNumber != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.local_shipping, size: 16, color: Colors.grey.shade500),
                    const SizedBox(width: 8),
                    Text(order.vehicleNumber!),
                  ],
                ),
              ],
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total', style: TextStyle(color: Colors.grey.shade600)),
                  Text(
                    AppFormatters.currency(order.totalAmount),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
                  ),
                ],
              ),
              if (!RolePermissions.canViewFinanceOnly(userRole)) ...[
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Collected', style: Theme.of(context).textTheme.bodySmall),
                    Text(AppFormatters.currency(order.collectedAmount)),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onTap,
                      child: const Text('Details'),
                    ),
                  ),
                  if (onPayment != null && RolePermissions.canCollectPayment(userRole)) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: onPayment,
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.success),
                        child: const Text('Pay'),
                      ),
                    ),
                  ],
                  if (onSecurityCheck != null &&
                      RolePermissions.canPerformSecurityCheck(userRole)) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: onSecurityCheck,
                        child: const Text('Check'),
                      ),
                    ),
                  ],
                ],
              ),
              if (onTransfer != null && RolePermissions.canTransferOrders(userRole))
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onTransfer,
                      icon: const Icon(Icons.swap_horiz, size: 18),
                      label: const Text('Transfer'),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
