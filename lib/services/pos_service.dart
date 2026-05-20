import 'api_service.dart';

class POSService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>> completeSale(Map<String, dynamic> saleData) async {
    try {
      final response = await _apiService.post('/tenant/pos/complete-sale', data: saleData);
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<dynamic>> getTransactions() async {
    try {
      final response = await _apiService.get('/tenant/transactions');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> processReturn({
    required String originalTransactionId,
    required Map<String, num> returnQtys,
    String? reason,
    String? refundMethod,
  }) async {
    try {
      final response = await _apiService.post(
        '/tenant/pos/process-return',
        data: {
          'original_transaction_id': originalTransactionId,
          'return_qtys': returnQtys,
          'reason': reason,
          'refund_method': refundMethod,
        },
      );
      return response.data;
    } catch (e) {
      rethrow;
    }
  }
}
