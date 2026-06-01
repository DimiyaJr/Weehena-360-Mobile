import '../config/app_config.dart';
import '../models/product_model.dart';
import 'api_service.dart';
import 'mock_data_service.dart';

class InventoryService {
  InventoryService({required ApiService api}) : _api = api;

  final ApiService _api;
  final _mock = MockDataService.instance;

  Future<List<ProductModel>> getProducts({
    String? search,
    String? category,
  }) async {
    if (AppConfig.useMockData) {
      _mock.init();
      await _mock.simulateDelay();
      var list = _mock.products;
      if (search != null && search.isNotEmpty) {
        final q = search.toLowerCase();
        list = list
            .where((p) =>
                p.name.toLowerCase().contains(q) ||
                p.sku.toLowerCase().contains(q))
            .toList();
      }
      if (category != null && category.isNotEmpty && category != 'All') {
        list = list.where((p) => p.category == category).toList();
      }
      return list;
    }

    final query = <String, String>{};
    if (search != null) query['search'] = search;
    if (category != null) query['category'] = category;

    final data =
        await _api.get('/api/products', query: query, cacheKey: 'products');
    final list = (data is Map ? data['data'] : data) as List<dynamic>;
    return list
        .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<ProductModel> getProduct(String id) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      return _mock.products.firstWhere((p) => p.id == id);
    }

    final data = await _api.get('/api/products/$id', cacheKey: 'product_$id');
    return ProductModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ProductModel> createProduct(Map<String, dynamic> payload) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      final product = ProductModel.fromJson({
        'id': 'p${_mock.products.length + 1}',
        ...payload,
      });
      _mock.addProduct(product);
      return product;
    }

    final data = await _api.post('/api/products', body: payload);
    return ProductModel.fromJson(data as Map<String, dynamic>);
  }

  Future<ProductModel> updateProduct(
    String id,
    Map<String, dynamic> payload,
  ) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      final idx = _mock.productIndex(id);
      final existing = _mock.products[idx];
      final updated = existing.copyWith(
        name: payload['name'] as String?,
        sku: payload['sku'] as String?,
        category: payload['category'] as String?,
        stockQuantity: (payload['stock_quantity'] as num?)?.toDouble(),
        basePrice: (payload['base_price'] as num?)?.toDouble(),
        description: payload['description'] as String?,
      );
      _mock.setProduct(idx, updated);
      return updated;
    }

    final data = await _api.put('/api/products/$id', body: payload);
    return ProductModel.fromJson(data as Map<String, dynamic>);
  }

  Future<void> deleteProduct(String id) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      _mock.removeProduct(id);
      return;
    }
    await _api.delete('/api/products/$id');
  }

  Future<ProductModel> updateStock(String id, double quantity) async {
    if (AppConfig.useMockData) {
      await _mock.simulateDelay();
      final idx = _mock.productIndex(id);
      final updated =
          _mock.products[idx].copyWith(stockQuantity: quantity);
      _mock.setProduct(idx, updated);
      return updated;
    }

    final data = await _api.put('/api/products/$id/stock', body: {
      'stock_quantity': quantity,
    });
    return ProductModel.fromJson(data as Map<String, dynamic>);
  }

  List<String> getCategories() {
    _mock.init();
    final cats = _mock.products.map((p) => p.category).toSet().toList();
    cats.sort();
    return ['All', ...cats];
  }
}
