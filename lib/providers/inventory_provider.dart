import 'package:flutter/foundation.dart';

import '../models/product_model.dart';
import '../services/api_exception.dart';
import '../services/inventory_service.dart';
import '../utils/constants.dart';

class InventoryProvider extends ChangeNotifier {
  InventoryProvider({required InventoryService inventoryService})
      : _inventoryService = inventoryService;

  final InventoryService _inventoryService;

  List<ProductModel> _products = [];
  ProductModel? _selectedProduct;
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _categoryFilter = 'All';

  List<ProductModel> get products => _products;
  ProductModel? get selectedProduct => _selectedProduct;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get categoryFilter => _categoryFilter;

  List<ProductModel> get lowStockProducts =>
      _products.where((p) => p.stockLevel != StockLevel.good).toList();

  List<String> get categories => _inventoryService.getCategories();

  Future<void> loadProducts({bool force = false}) async {
    if (_isLoading && !force) return;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _products = await _inventoryService.getProducts(
        search: _searchQuery.isEmpty ? null : _searchQuery,
        category: _categoryFilter,
      );
    } on ApiException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = 'Failed to load products';
    }
    _isLoading = false;
    notifyListeners();
  }

  void setSearch(String query) {
    _searchQuery = query;
    loadProducts(force: true);
  }

  void setCategory(String category) {
    _categoryFilter = category;
    loadProducts(force: true);
  }

  Future<void> loadProduct(String id) async {
    _isLoading = true;
    notifyListeners();
    try {
      _selectedProduct = await _inventoryService.getProduct(id);
    } on ApiException catch (e) {
      _error = e.message;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> saveProduct(Map<String, dynamic> payload, {String? id}) async {
    try {
      if (id == null) {
        await _inventoryService.createProduct(payload);
      } else {
        await _inventoryService.updateProduct(id, payload);
      }
      await loadProducts(force: true);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
    }
    notifyListeners();
    return false;
  }

  Future<bool> updateStock(String id, double quantity) async {
    try {
      _selectedProduct = await _inventoryService.updateStock(id, quantity);
      await loadProducts(force: true);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
    }
    notifyListeners();
    return false;
  }

  Future<bool> deleteProduct(String id) async {
    try {
      await _inventoryService.deleteProduct(id);
      await loadProducts(force: true);
      return true;
    } on ApiException catch (e) {
      _error = e.message;
    }
    notifyListeners();
    return false;
  }
}
