import 'package:flutter/material.dart';
import '../models/customer.dart';
import '../services/customer_service.dart';

class CustomerProvider with ChangeNotifier {
  final CustomerService _customerService = CustomerService();
  List<Customer> _customers = [];
  bool _isLoading = false;
  String? _error;

  List<Customer> get customers => _customers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCustomers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _customers = await _customerService.getCustomers();
    } catch (e) {
      _error = 'Imeshindwa kupakia wateja';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addCustomer(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _customerService.addCustomer(data);
      await fetchCustomers();
      return true;
    } catch (e) {
      _error = 'Imeshindwa kuongeza mteja';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateCustomer(String id, Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _customerService.updateCustomer(id, data);
      await fetchCustomers();
      return true;
    } catch (e) {
      _error = 'Imeshindwa kuhuisha mteja';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Customer> searchCustomers(String query) {
    if (query.isEmpty) return _customers;
    return _customers.where((c) => 
      c.name.toLowerCase().contains(query.toLowerCase()) || 
      (c.phone?.contains(query) ?? false)
    ).toList();
  }

  Future<bool> sendDebtReminder(String customerId) async {
    try {
      await _customerService.sendDebtReminder(customerId);
      return true;
    } catch (e) {
      _error = 'Imeshindwa kutuma ujumbe wa deni';
      return false;
    }
  }
}
