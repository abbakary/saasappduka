import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/category_service.dart';

class CategoryProvider with ChangeNotifier {
  final CategoryService _categoryService = CategoryService();
  List<Category> _categories = [];
  bool _isLoading = false;
  String? _error;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCategories() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _categories = await _categoryService.getCategories();
    } catch (e) {
      _error = 'Imeshindwa kupakia makundi'; // Swahili: Failed to load categories
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createCategory(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return false;
    final id = 'cat-${DateTime.now().millisecondsSinceEpoch}';
    return addCategory({
      'id': id,
      'name': trimmed,
      'sort_order': 0,
      'is_active': true,
    });
  }

  Future<bool> addCategory(Map<String, dynamic> categoryData) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _categoryService.addCategory(categoryData);
      await fetchCategories();
      return true;
    } catch (e) {
      _error = 'Imeshindwa kuongeza kundi';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateCategory(String id, Map<String, dynamic> categoryData) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _categoryService.updateCategory(id, categoryData);
      await fetchCategories();
      return true;
    } catch (e) {
      _error = 'Imeshindwa kuhuisha kundi';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteCategory(String id) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _categoryService.deleteCategory(id);
      await fetchCategories();
      return true;
    } catch (e) {
      _error = 'Imeshindwa kufuta kundi';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
