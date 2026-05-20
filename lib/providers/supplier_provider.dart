import 'package:flutter/material.dart';
import '../models/purchase.dart';
import '../services/supplier_service.dart';

class SupplierProvider with ChangeNotifier {
  final SupplierService _supplierService = SupplierService();
  List<Supplier> _suppliers = [];
  bool _isLoading = false;
  String? _error;

  List<Supplier> get suppliers => _suppliers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchSuppliers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _suppliers = await _supplierService.getSuppliers();
    } catch (e) {
      _error = 'Imeshindwa kupakia wauzaji';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addSupplier(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _supplierService.addSupplier(data);
      await fetchSuppliers();
      return true;
    } catch (e) {
      _error = 'Imeshindwa kuongeza muuzaji';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateSupplier(String id, Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _supplierService.updateSupplier(id, data);
      await fetchSuppliers();
      return true;
    } catch (e) {
      _error = 'Imeshindwa kuhuisha muuzaji';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Supplier> searchSuppliers(String query) {
    if (query.isEmpty) return _suppliers;
    return _suppliers.where((s) => 
      s.name.toLowerCase().contains(query.toLowerCase()) || 
      (s.phone?.contains(query) ?? false)
    ).toList();
  }
}
