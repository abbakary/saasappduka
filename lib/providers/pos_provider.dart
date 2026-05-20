import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/customer.dart';
import '../models/transaction.dart' as model;
import '../services/pos_service.dart';
import '../services/inventory_service.dart';

class POSProvider with ChangeNotifier {
  final POSService _posService = POSService();
  final InventoryService _inventoryService = InventoryService();
  
  final List<Map<String, dynamic>> _cart = [];
  Customer? _selectedCustomer;
  String _paymentMethod = 'cash'; // 'cash', 'credit', 'mobile_money'
  double _discountAmount = 0;
  double _taxPercent = 0;
  double _amountPaid = 0;
  bool _isLoading = false;
  String? _error;
  dynamic _lastTransaction;
  List<model.Transaction> _sales = [];
  List<model.Transaction> _returns = [];

  List<Map<String, dynamic>> get cart => _cart;
  Customer? get selectedCustomer => _selectedCustomer;
  String get paymentMethod => _paymentMethod;
  double get discountAmount => _discountAmount;
  double get taxPercent => _taxPercent;
  double get amountPaid => _amountPaid;
  bool get isLoading => _isLoading;
  String? get error => _error;
  dynamic get lastTransaction => _lastTransaction;
  List<model.Transaction> get sales => _sales;
  List<model.Transaction> get returnsList => _returns;

  double get subtotal => _cart.fold(0.0, (sum, item) {
        final p = item['product'] as Product;
        final q = (item['quantity'] as num).toDouble();
        return sum + p.price * q;
      });
  double get taxAmount => (subtotal - _discountAmount) * (_taxPercent / 100);
  double get total => subtotal - _discountAmount + taxAmount;
  double get amountDue => total > _amountPaid ? total - _amountPaid : 0.0;
  double get changeAmount => _amountPaid > total ? _amountPaid - total : 0.0;

  double _cartUnitsForProduct(String productId) {
    return _cart
        .where((item) => (item['product'] as Product).id == productId)
        .fold<double>(0, (sum, item) => sum + (item['quantity'] as num).toDouble());
  }

  // KPI Calculations (Net Sales = Sales - Returns)
  double get todaySales {
    final now = DateTime.now();
    final todaySalesList = _sales.where((s) {
      final localDate = s.createdAt.toLocal();
      return localDate.year == now.year && 
             localDate.month == now.month && 
             localDate.day == now.day;
    });
    
    final todayReturnsList = _returns.where((r) {
      final localDate = r.createdAt.toLocal();
      return localDate.year == now.year && 
             localDate.month == now.month && 
             localDate.day == now.day;
    });
    
    return todaySalesList.fold(0.0, (sum, s) => sum + s.total) - 
           todayReturnsList.fold(0.0, (sum, r) => sum + r.total);
  }

  double get monthlySales {
    final now = DateTime.now();
    final monthlySalesList = _sales.where((s) {
      final localDate = s.createdAt.toLocal();
      return localDate.year == now.year && localDate.month == now.month;
    });
    
    final monthlyReturnsList = _returns.where((r) {
      final localDate = r.createdAt.toLocal();
      return localDate.year == now.year && localDate.month == now.month;
    });
    
    return monthlySalesList.fold(0.0, (sum, s) => sum + s.total) - 
           monthlyReturnsList.fold(0.0, (sum, r) => sum + r.total);
  }

  double get monthlyProfit {
    final now = DateTime.now();
    final monthlySalesList = _sales.where((s) {
      final localDate = s.createdAt.toLocal();
      return localDate.year == now.year && localDate.month == now.month;
    });
    
    final monthlyReturnsList = _returns.where((r) {
      final localDate = r.createdAt.toLocal();
      return localDate.year == now.year && localDate.month == now.month;
    });

    double salesProfit = monthlySalesList.fold(0.0, (sum, s) {
      double cost = s.items.fold(0.0, (itemSum, item) => itemSum + (item.costPrice * item.quantity));
      return sum + (s.total - cost);
    });
    
    double returnsLoss = monthlyReturnsList.fold(0.0, (sum, r) {
      double cost = r.items.fold(0.0, (itemSum, item) => itemSum + (item.costPrice * item.quantity));
      return sum + (r.total - cost);
    });

    return salesProfit - returnsLoss;
  }

  double get todayProfit {
    final now = DateTime.now();
    final todaySalesList = _sales.where((s) {
      final localDate = s.createdAt.toLocal();
      return localDate.year == now.year && localDate.month == now.month && localDate.day == now.day;
    });
    
    final todayReturnsList = _returns.where((r) {
      final localDate = r.createdAt.toLocal();
      return localDate.year == now.year && localDate.month == now.month && localDate.day == now.day;
    });

    double salesProfit = todaySalesList.fold(0.0, (sum, s) {
      double cost = s.items.fold(0.0, (itemSum, item) => itemSum + (item.costPrice * item.quantity));
      return sum + (s.total - cost);
    });
    
    double returnsLoss = todayReturnsList.fold(0.0, (sum, r) {
      double cost = r.items.fold(0.0, (itemSum, item) => itemSum + (item.costPrice * item.quantity));
      return sum + (r.total - cost);
    });

    return salesProfit - returnsLoss;
  }

  int get todaySalesCount {
    final now = DateTime.now();
    return _sales.where((s) {
      final localDate = s.createdAt.toLocal();
      return localDate.year == now.year && 
             localDate.month == now.month && 
             localDate.day == now.day;
    }).length;
  }

  Future<void> fetchSales({String? cashierId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _posService.getTransactions();
      final all = data.map((json) => model.Transaction.fromJson(json)).toList();
      
      List<model.Transaction> filtered = all;
      // If cashierId is provided, filter by it (useful for admins looking at specific cashier)
      // If it's null, we use all results (which might already be filtered by backend if current user is a cashier)
      if (cashierId != null && cashierId.isNotEmpty) {
        filtered = all.where((t) => t.cashierId == cashierId).toList();
      }

      _sales = filtered.where((t) => t.type == 'sale').toList();
      _returns = filtered.where((t) => t.type == 'return' || t.transactionNumber.startsWith('RTN-') || t.transactionNumber.startsWith('RET-')).toList();
      _sales.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _returns.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      debugPrint('Fetched ${_sales.length} sales and ${_returns.length} returns');
    } catch (e) {
      _error = e.toString();
      debugPrint('fetchSales Error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> processReturn({
    required model.Transaction original,
    required Map<String, num> returnQtys,
    String? reason,
    String refundMethod = 'cash',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final normalizedRefundMethod = refundMethod == 'mobile' ? 'mobile_money' : refundMethod;
      final sanitizedQtys = <String, num>{};
      returnQtys.forEach((key, value) {
        if (key.trim().isNotEmpty && value > 0) {
          sanitizedQtys[key] = value;
        }
      });

      if (sanitizedQtys.isEmpty) {
        _error = 'Chagua angalau bidhaa 1 yenye kiasi sahihi cha kurejesha';
        return false;
      }

      await _posService.processReturn(
        originalTransactionId: original.id,
        returnQtys: sanitizedQtys,
        reason: reason,
        refundMethod: normalizedRefundMethod,
      );
      await fetchSales();
      return true;
    } catch (e) {
      _error = 'Imeshindwa kuchakata marejesho: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool addToCart(Product product, {int quantity = 1}) {
    _error = null;
    if (quantity <= 0) return false;
    if (product.quantity <= 0) {
      _error = '${product.name}: hakuna stoo';
      notifyListeners();
      return false;
    }
    final current = _cartUnitsForProduct(product.id);
    if (current + quantity > product.quantity) {
      final u = product.unit ?? 'pcs';
      final maxStr = product.quantity == product.quantity.roundToDouble()
          ? product.quantity.toStringAsFixed(0)
          : product.quantity.toStringAsFixed(2);
      _error =
          '${product.name}: stoo ni $maxStr $u tu (kwenye kikapu: ${current.toStringAsFixed(0)})';
      notifyListeners();
      return false;
    }
    final index = _cart.indexWhere((item) => (item['product'] as Product).id == product.id && item['batchNumber'] == null);
    if (index >= 0) {
      _cart[index]['quantity'] = (_cart[index]['quantity'] as num).toInt() + quantity;
    } else {
      _cart.add({
        'product': product,
        'quantity': quantity,
        'batchNumber': null,
      });
    }
    notifyListeners();
    return true;
  }

  bool addToCartPharmacy(Product product, {int quantity = 1, bool isPack = false}) {
    _error = null;
    if (quantity <= 0) return false;
    if (product.quantity <= 0) {
      _error = '${product.name}: hakuna stoo';
      notifyListeners();
      return false;
    }
    final current = _cartUnitsForProduct(product.id);
    if (current + quantity > product.quantity) {
      final u = product.unit ?? 'pcs';
      final maxStr = product.quantity == product.quantity.roundToDouble()
          ? product.quantity.toStringAsFixed(0)
          : product.quantity.toStringAsFixed(2);
      _error = '${product.name}: stoo ni $maxStr $u tu';
      notifyListeners();
      return false;
    }
    // FEFO: First Expire First Out logic
    final batches = product.batches ?? [];
    // Sort batches by expiry date
    batches.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));

    double remainingQty = quantity.toDouble();

    if (batches.isNotEmpty) {
      for (var batch in batches) {
        if (remainingQty <= 0) break;
        if (batch.quantity <= 0) continue;

        double deduct = batch.quantity < remainingQty ? batch.quantity : remainingQty;
        
        final index = _cart.indexWhere((item) => 
          (item['product'] as Product).id == product.id && 
          item['batchNumber'] == batch.batchNumber
        );

        if (index >= 0) {
          _cart[index]['quantity'] =
              (_cart[index]['quantity'] as num).toInt() + deduct.toInt();
        } else {
          _cart.add({
            'product': product,
            'quantity': deduct.toInt(),
            'batchNumber': batch.batchNumber,
            'expiryDate': batch.expiryDate,
            'isPack': isPack,
          });
        }
        remainingQty -= deduct;
      }
    }

    // Fallback if no batches or quantity remains
    if (remainingQty > 0) {
      final index = _cart.indexWhere((item) => 
        (item['product'] as Product).id == product.id && 
        item['batchNumber'] == null
      );
      if (index >= 0) {
        _cart[index]['quantity'] = (_cart[index]['quantity'] as num).toInt() + remainingQty.toInt();
      } else {
        _cart.add({
          'product': product,
          'quantity': remainingQty.toInt(),
          'batchNumber': null,
          'isPack': isPack,
        });
      }
    }
    notifyListeners();
    return true;
  }

  Future<Product?> scanProduct(String code) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final product = await _inventoryService.getProductByCode(code);
      if (product != null) {
        // Determine if product is pharmacy-type
        final isPharmacy = product.businessType == 'pharmacy' 
            || product.genericName != null 
            || product.dosage != null 
            || product.form != null;
        final ok = isPharmacy ? addToCartPharmacy(product) : addToCart(product);
        if (!ok) return null;
        return product;
      } else {
        _error = 'Bidhaa haijapatikana (Product not found)';
        return null;
      }
    } catch (e) {
      _error = 'Hitilafu: ${e.toString()}';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void removeFromCart(int index) {
    final q = (_cart[index]['quantity'] as num).toInt();
    if (q > 1) {
      _cart[index]['quantity'] = q - 1;
    } else {
      _cart.removeAt(index);
    }
    notifyListeners();
  }

  void setPaymentMethod(String method) {
    _paymentMethod = method;
    notifyListeners();
  }

  void setDiscount(double amount) {
    _discountAmount = amount;
    notifyListeners();
  }

  void setTax(double percent) {
    _taxPercent = percent;
    notifyListeners();
  }

  void setAmountPaid(double amount) {
    _amountPaid = amount;
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    _selectedCustomer = null;
    _paymentMethod = 'cash';
    _discountAmount = 0;
    _taxPercent = 0;
    _amountPaid = 0;
    notifyListeners();
  }

  void selectCustomer(Customer? customer) {
    _selectedCustomer = customer;
    notifyListeners();
  }

  Future<bool> submitSale() async {
    if (_cart.isEmpty) return false;

    for (final item in _cart) {
      final product = item['product'] as Product;
      final q = (item['quantity'] as num).toDouble();
      if (q > product.quantity + 1e-6) {
        _error =
            'Haiwezekani: idadi ya ${product.name} ni kubwa kuliko stoo (${product.quantity.toStringAsFixed(0)}).';
        notifyListeners();
        return false;
      }
    }
    
    // Logic from Next.js: if there's amount due, it must be marked as credit
    if (amountDue > 0 && _paymentMethod != 'credit') {
      _error = 'Kiasi kilichobaki lazima kiwe mkopo';
      notifyListeners();
      return false;
    }

    if (_paymentMethod == 'credit' && _selectedCustomer == null) {
      _error = 'Mteja lazima achaguliwe kwa mauzo ya mkopo';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final saleData = {
        'transaction_number': 'TXN-${DateTime.now().millisecondsSinceEpoch}',
        'type': 'sale',
        'status': 'completed',
        'customer_id': _selectedCustomer?.id,
        'customer_name': _selectedCustomer?.name,
        'items': _cart.map((item) {
          final product = item['product'] as Product;
          return {
            'product_id': product.id,
            'name': product.name,
            'quantity': item['quantity'],
            'price': product.price,
            'cost_price': product.costPrice ?? 0,
            'discount': 0,
            // Pharmacy-specific fields
            if (item['batchNumber'] != null) 'batch_number': item['batchNumber'],
            if (item['expiryDate'] != null) 'expiry_date': (item['expiryDate'] as DateTime).toIso8601String(),
            if (product.dosage != null) 'dosage': product.dosage,
            if (product.requiresPrescription) 'requires_prescription': product.requiresPrescription,
            if (item['isPack'] == true) 'is_pack': true,
          };
        }).toList(),
        'subtotal': subtotal,
        'discount_amount': _discountAmount,
        'tax_amount': taxAmount,
        'total': total,
        'payment_method': _paymentMethod,
        'amount_paid': _amountPaid,
        'amount_due': amountDue,
      };

      final result = await _posService.completeSale(saleData);
      _lastTransaction = result;
      clearCart();
      await fetchSales(); // Refresh sales list
      return true;
    } catch (e) {
      _error = 'Imeshindwa kukamilisha mauzo: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
