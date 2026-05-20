import 'api_service.dart';

class ReportService {
  final ApiService _apiService = ApiService();

  Future<void> sendDailyReport(String phoneNumber) async {
    try {
      await _apiService.post('/tenant/reports/send-daily', data: {
        'phone_number': phoneNumber,
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> sendReceipt(String transactionId, String phoneNumber) async {
    try {
      // The receipt send endpoint is outside the tenant prefix in main.py, but ApiService prepends baseUrl.
      // Wait, let's look at ApiService baseUrl: it's '/api/v1'. The endpoint in main.py is '/api/v1/receipts/...'.
      // So path should be '/receipts/$transactionId/send'.
      await _apiService.post('/receipts/$transactionId/send', data: {
        'phone_number': phoneNumber,
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<List<String>> getInsights({String language = 'en'}) async {
    try {
      final response = await _apiService.get('/tenant/insights', queryParameters: {'language': language});
      if (response.data != null && response.data['insights'] != null) {
        return List<String>.from(response.data['insights']);
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> closeShift(double actualCash, String notes) async {
    try {
      final response = await _apiService.post('/tenant/shift/close', data: {
        'actual_cash': actualCash,
        'notes': notes,
      });
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getShiftSummary() async {
    try {
      final response = await _apiService.get('/tenant/shift/summary');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }
}
