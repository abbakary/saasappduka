import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/inventory_service.dart';

class InventoryProvider with ChangeNotifier {
  final InventoryService _inventoryService = InventoryService();
  List<Product> _products = [];
  bool _isLoading = false;
  String? _error;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get error => _error;

  int get lowStockCount => _products.where((p) => p.quantity <= (p.minStock ?? 5)).length;

  Future<void> fetchProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _products = await _inventoryService.getProducts();
      if (_products.isEmpty) {
        debugPrint('InventoryProvider: No products returned from API');
      } else {
        debugPrint('InventoryProvider: Loaded ${_products.length} products');
      }
    } catch (e) {
      debugPrint('InventoryProvider Error: $e');
      _error = 'Imeshindwa kupakia bidhaa: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Product> searchProducts(String query) {
    if (query.isEmpty) return _products;
    return _products.where((p) => 
      p.name.toLowerCase().contains(query.toLowerCase()) || 
      (p.sku?.toLowerCase().contains(query.toLowerCase()) ?? false)
    ).toList();
  }

  Future<Product?> createProduct(Map<String, dynamic> productData) async {
    _isLoading = true;
    notifyListeners();
    try {
      final newProduct = await _inventoryService.addProduct(productData);
      await fetchProducts();
      return newProduct;
    } catch (e) {
      _error = 'Imeshindwa kuongeza bidhaa';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addProduct(Map<String, dynamic> productData) async {
    final product = await createProduct(productData);
    return product != null;
  }

  Future<bool> updateProduct(String id, Map<String, dynamic> productData) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _inventoryService.updateProduct(id, productData);
      await fetchProducts();
      return true;
    } catch (e) {
      _error = 'Imeshindwa kuhuisha bidhaa';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteProduct(String id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _inventoryService.deleteProduct(id);
      await fetchProducts();
      return true;
    } catch (e) {
      _error = 'Imeshindwa kufuta bidhaa';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
