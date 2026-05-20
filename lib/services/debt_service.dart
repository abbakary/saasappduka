import 'api_service.dart';

class DebtService {
  final ApiService _apiService = ApiService();

  Future<List<dynamic>> getDebts() async {
    try {
      final response = await _apiService.get('/tenant/debts');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> recordPayment(String debtId, double amount, String method) async {
    try {
      await _apiService.post('/tenant/debts/$debtId/record-payment', data: {
        'amount': amount,
        'payment_method': method,
      });
    } catch (e) {
      rethrow;
    }
  }
}
