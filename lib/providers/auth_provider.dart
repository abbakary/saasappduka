import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/company.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  User? _user;
  Company? _company;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  Company? get company => _company;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _authService.login(email, password);
      if (data != null) {
        await checkAuthStatus();
        return true;
      }
      _error = 'Baruapepe au nenosiri si sahihi';
      return false;
    } catch (e) {
      // Use the actual error message from the service
      _error = e.toString().replaceFirst('Exception: ', '');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();
    try {
      final data = await _authService.getMe();
      if (data != null) {
        _user = User.fromJson(data['user']);
        if (data['company'] != null) {
          _company = Company.fromJson(data['company']);
        }
      } else {
        _user = null;
        _company = null;
      }
    } catch (e) {
      _user = null;
      _company = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    _company = null;
    notifyListeners();
  }

  Future<bool> updateCompany(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final updated = await _authService.updateCompany(data);
      if (updated != null) {
        _company = Company.fromJson(updated);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _error = 'Imeshindwa kuhuisha kampuni';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
