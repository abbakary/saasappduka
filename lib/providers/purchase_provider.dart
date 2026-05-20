import 'package:flutter/material.dart';
import '../models/purchase.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class PurchaseProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  final List<Map<String, dynamic>> _cart = [];
  Supplier? _selectedSupplier;
  bool _isLoading = false;
  String? _error;
  bool _autoCreateProductsOnReceive = false;

  List<Map<String, dynamic>> get cart => _cart;
  Supplier? get selectedSupplier => _selectedSupplier;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get autoCreateProductsOnReceive => _autoCreateProductsOnReceive;

  double get total => _cart.fold(0.0, (sum, item) {
        final cost = (item['cost_price'] as num).toDouble();
        final qty = (item['quantity'] as num).toDouble();
        return sum + cost * qty;
      });

  void setAutoCreateProductsOnReceive(bool value) {
    _autoCreateProductsOnReceive = value;
    notifyListeners();
  }

  void addToCart(
    Product product,
    double costPrice,
    double quantity, {
    double? sellingPrice,
  }) {
    final sell = sellingPrice ?? product.price;
    final unit = product.unit ?? 'piece';
    final index = _cart.indexWhere((item) => (item['product'] as Product).id == product.id);
    if (index >= 0) {
      _cart[index]['quantity'] = (_cart[index]['quantity'] as num).toDouble() + quantity;
      _cart[index]['cost_price'] = costPrice;
      _cart[index]['selling_price'] = sell;
      _cart[index]['unit'] = unit;
    } else {
      _cart.add({
        'product': product,
        'quantity': quantity,
        'cost_price': costPrice,
        'selling_price': sell,
        'unit': unit,
      });
    }
    notifyListeners();
  }

  void removeFromCart(int index) {
    _cart.removeAt(index);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  void resetPurchaseSession() {
    _cart.clear();
    _selectedSupplier = null;
    notifyListeners();
  }

  void selectSupplier(Supplier? supplier) {
    _selectedSupplier = supplier;
    notifyListeners();
  }

  Future<bool> submitOrder() async {
    if (_cart.isEmpty || _selectedSupplier == null) {
      _error = 'Tafadhali chagua muuzaji na bidhaa';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final ts = DateTime.now().millisecondsSinceEpoch;
      final orderId = 'po-$ts';
      final orderData = {
        'id': orderId,
        'order_number': 'PO-$ts',
        'supplier_id': _selectedSupplier!.id,
        'supplier_name': _selectedSupplier!.name,
        'status': 'ordered',
        'items': _cart.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          final product = item['product'] as Product;
          final qty = (item['quantity'] as num).toDouble();
          final unitCost = (item['cost_price'] as num).toDouble();
          final sell = (item['selling_price'] as num?)?.toDouble();
          final unit = (item['unit'] ?? product.unit ?? 'piece').toString();
          return {
            'id': 'poi_${ts}_$i',
            'product_id': product.id,
            'product_name': product.name,
            'sku': product.sku ?? '',
            'orderedQuantity': qty,
            'receivedQuantity': 0,
            'unit': unit,
            'unitCost': unitCost,
            if (sell != null) 'selling_price': sell,
            'total': qty * unitCost,
          };
        }).toList(),
        'subtotal': total,
        'discount_amount': 0,
        'tax_amount': 0,
        'shipping_cost': 0,
        'other_costs': 0,
        'total': total,
        'amount_paid': 0,
        'amount_due': total,
      };

      await _apiService.post('/tenant/purchase_orders', data: orderData);
      _cart.clear();
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Imeshindwa kuhifadhi oda: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> receiveOrderItems(
    String orderId,
    Map<String, dynamic> receiveQtys,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _apiService.post('/tenant/purchase_orders/$orderId/receive', data: {
        'receive_qtys': receiveQtys,
        'auto_create_products': _autoCreateProductsOnReceive,
      });
      return true;
    } catch (e) {
      _error = 'Imeshindwa kupokea bidhaa: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
