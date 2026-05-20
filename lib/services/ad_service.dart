import '../models/advertisement.dart';
import 'api_service.dart';

class AdService {
  final ApiService _apiService = ApiService();

  Future<List<Advertisement>> getAdvertisements() async {
    try {
      final response = await _apiService.get('/tenant/ads?placement=dashboard');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => Advertisement.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching ads: $e');
      return [];
    }
  }

  // Add more methods like trackClick if needed in the future
}
