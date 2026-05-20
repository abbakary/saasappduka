import 'package:dio/dio.dart';
import '../models/product.dart';
import 'api_service.dart';

class InventoryService {
  final ApiService _apiService = ApiService();

  Future<List<Product>> getProducts() async {
    try {
      final response = await _apiService.get('/tenant/products');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => Product.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<Product?> getProductByCode(String code) async {
    try {
      final response = await _apiService.get('/tenant/products/by-code/$code');
      if (response.statusCode == 200) {
        return Product.fromJson(response.data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<Product> addProduct(Map<String, dynamic> productData) async {
    try {
      final response = await _apiService.post('/tenant/products', data: productData);
      return Product.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<Product> updateProduct(String id, Map<String, dynamic> productData) async {
    try {
      final response = await _apiService.patch('/tenant/products/$id', data: productData);
      return Product.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _apiService.delete('/tenant/products/$id');
    } catch (e) {
      rethrow;
    }
  }

  Future<String> uploadProductImage(String productId, String filePath) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
      });
      final response = await _apiService.post(
        '/tenant/products/$productId/image-upload',
        data: formData,
      );
      if (response.statusCode == 200) {
        return response.data['image_url'];
      }
      throw Exception('Failed to upload image');
    } catch (e) {
      rethrow;
    }
  }
}
