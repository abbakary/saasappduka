import 'api_service.dart';

class EventService {
  final ApiService _apiService = ApiService();

  Future<List<dynamic>> listEvents({String language = 'en'}) async {
    final response = await _apiService.get('/tenant/events', queryParameters: {'language': language});
    return response.data;
  }

  Future<Map<String, dynamic>> createEvent(Map<String, dynamic> payload) async {
    final response = await _apiService.post('/tenant/events', data: payload);
    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> updateEvent(String id, Map<String, dynamic> payload) async {
    final response = await _apiService.patch('/tenant/events/$id', data: payload);
    return Map<String, dynamic>.from(response.data);
  }

  Future<void> deleteEvent(String id) async {
    await _apiService.delete('/tenant/events/$id');
  }
}

