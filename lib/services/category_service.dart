import '../models/category.dart';
import 'api_service.dart';

class CategoryService {
  final ApiService _apiService = ApiService();

  Future<List<Category>> getCategories() async {
    try {
      final response = await _apiService.get('/tenant/categories');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => Category.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      // For now return empty list if endpoint doesn't exist yet
      return [];
    }
  }

  Future<Category> addCategory(Map<String, dynamic> categoryData) async {
    try {
      final response = await _apiService.post('/tenant/categories', data: categoryData);
      return Category.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<Category> updateCategory(String id, Map<String, dynamic> categoryData) async {
    try {
      final response = await _apiService.put('/tenant/categories/$id', data: categoryData);
      return Category.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      await _apiService.delete('/tenant/categories/$id');
    } catch (e) {
      rethrow;
    }
  }
}
