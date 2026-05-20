import '../models/purchase.dart';
import 'api_service.dart';

class SupplierService {
  final ApiService _apiService = ApiService();

  Future<List<Supplier>> getSuppliers() async {
    try {
      final response = await _apiService.get('/tenant/suppliers');
      final List<dynamic> data = response.data;
      return data.map((json) => Supplier.fromJson(json)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<Supplier> addSupplier(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.post('/tenant/suppliers', data: data);
      return Supplier.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<Supplier> updateSupplier(String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiService.put('/tenant/suppliers/$id', data: data);
      return Supplier.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}
