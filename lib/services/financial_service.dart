import '../models/financial.dart';
import 'api_service.dart';

class FinancialService {
  final ApiService _apiService = ApiService();

  // Salary Endpoints
  Future<List<StaffSalary>> getSalaries() async {
    try {
      final response = await _apiService.get('/tenant/staff_salaries');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => StaffSalary.fromJson(json)).toList();
      }
      throw Exception('Imeshindwa kupata mishahara: ${response.statusCode}');
    } catch (e) {
      rethrow;
    }
  }

  Future<StaffSalary> addSalary(Map<String, dynamic> salaryData) async {
    try {
      final response = await _apiService.post('/tenant/staff_salaries', data: salaryData);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return StaffSalary.fromJson(response.data);
      }
      throw Exception('Imeshindwa kurekodi mshahara: ${response.statusCode}');
    } catch (e) {
      rethrow;
    }
  }

  Future<StaffSalary> updateSalary(String id, Map<String, dynamic> salaryData) async {
    try {
      final response = await _apiService.patch('/tenant/staff_salaries/$id', data: salaryData);
      if (response.statusCode == 200) {
        return StaffSalary.fromJson(response.data);
      }
      throw Exception('Imeshindwa kurekebisha mshahara: ${response.statusCode}');
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteSalary(String id) async {
    try {
      final response = await _apiService.delete('/tenant/staff_salaries/$id');
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Imeshindwa kufuta mshahara: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Expenditure Endpoints
  Future<List<Expenditure>> getExpenditures() async {
    try {
      final response = await _apiService.get('/tenant/expenditures');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => Expenditure.fromJson(json)).toList();
      }
      throw Exception('Imeshindwa kupata matumizi: ${response.statusCode}');
    } catch (e) {
      rethrow;
    }
  }

  Future<Expenditure> addExpenditure(Map<String, dynamic> expenditureData) async {
    try {
      final response = await _apiService.post('/tenant/expenditures', data: expenditureData);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return Expenditure.fromJson(response.data);
      }
      throw Exception('Imeshindwa kurekodi matumizi: ${response.statusCode}');
    } catch (e) {
      rethrow;
    }
  }

  Future<Expenditure> updateExpenditure(String id, Map<String, dynamic> expenditureData) async {
    try {
      final response = await _apiService.patch('/tenant/expenditures/$id', data: expenditureData);
      if (response.statusCode == 200) {
        return Expenditure.fromJson(response.data);
      }
      throw Exception('Imeshindwa kurekebisha matumizi: ${response.statusCode}');
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteExpenditure(String id) async {
    try {
      final response = await _apiService.delete('/tenant/expenditures/$id');
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Imeshindwa kufuta matumizi: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getFinanceOverview({String period = 'this_month'}) async {
    final response = await _apiService.get('/tenant/finance/overview', queryParameters: {'period': period});
    if (response.statusCode == 200) {
      return Map<String, dynamic>.from(response.data as Map);
    }
    throw Exception('Imeshindwa kupata mchanganuo wa fedha: ${response.statusCode}');
  }
}
