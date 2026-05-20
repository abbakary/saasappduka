import '../models/customer.dart';
import 'api_service.dart';

class CustomerService {
  final ApiService _apiService = ApiService();

  Future<List<Customer>> getCustomers() async {
    try {
      final response = await _apiService.get('/tenant/customers');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => Customer.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<Customer> addCustomer(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.post('/tenant/customers', data: data);
      return Customer.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<Customer> updateCustomer(String id, Map<String, dynamic> data) async {
    try {
      final response = await _apiService.put('/tenant/customers/$id', data: data);
      return Customer.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteCustomer(String id) async {
    try {
      await _apiService.delete('/tenant/customers/$id');
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendDebtReminder(String id) async {
    try {
      await _apiService.post('/tenant/customers/$id/remind-debt');
    } catch (e) {
      rethrow;
    }
  }
}
