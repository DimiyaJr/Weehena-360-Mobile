import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/inventory_provider.dart';
import '../../utils/formatters.dart';
import '../../utils/role_permissions.dart';
import '../../widgets/common/loading_overlay.dart';
import '../../widgets/common/stock_indicator.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InventoryProvider>().loadProduct(widget.productId);
    });
  }

  Future<void> _updateStock() async {
    final product = context.read<InventoryProvider>().selectedProduct;
    if (product == null) return;
    final c = TextEditingController(text: product.stockQuantity.toString());
    final qty = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Stock'),
        content: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: 'Quantity (${product.unit})'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, double.tryParse(c.text)),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (qty == null || !mounted) return;
    await context.read<InventoryProvider>().updateStock(widget.productId, qty);
    await context.read<InventoryProvider>().loadProduct(widget.productId);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<InventoryProvider>();
    final role = context.watch<AuthProvider>().user?.role ?? '';
    final product = provider.selectedProduct;
    final canEdit = RolePermissions.canManageProducts(role);

    return Scaffold(
      appBar: AppBar(
        title: Text(product?.name ?? 'Product'),
        actions: [
          if (canEdit && product != null)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => Navigator.pushNamed(
                context,
                AppRoutes.productForm,
                arguments: product.id,
              ),
            ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: provider.isLoading && product == null,
        child: product == null
            ? const Center(child: Text('Product not found'))
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  product.name,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                              StockIndicator(level: product.stockLevel),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('SKU: ${product.sku}'),
                          Text('Category: ${product.category}'),
                          const SizedBox(height: 16),
                          Text(
                            '${product.stockQuantity} ${product.unit} in stock',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            'Base price: ${AppFormatters.currency(product.basePrice)}',
                          ),
                          if (product.description != null) ...[
                            const SizedBox(height: 12),
                            Text(product.description!),
                          ],
                          if (canEdit) ...[
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: _updateStock,
                              icon: const Icon(Icons.inventory),
                              label: const Text('Update Stock'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Price Tiers',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (product.priceTiers.isEmpty)
                    Card(
                      child: ListTile(
                        title: Text(AppFormatters.currency(product.basePrice)),
                        subtitle: const Text('Standard'),
                      ),
                    )
                  else
                    ...product.priceTiers.map(
                      (t) => Card(
                        child: ListTile(
                          title: Text(t.name),
                          subtitle: Text('Min qty: ${t.minQuantity}'),
                          trailing: Text(AppFormatters.currency(t.price)),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
