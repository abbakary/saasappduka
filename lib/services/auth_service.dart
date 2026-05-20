import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import 'api_service.dart';
import '../models/user.dart';

class AuthService {
  final ApiService _apiService = ApiService();

  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await _apiService.post('/auth/login', data: {
        'email': email.trim().toLowerCase(),
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = response.data;
        final token = data['access_token'];
        
        if (token == null) {
          throw Exception('No access token received from server');
        }
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        
        return data;
      } else {
        throw Exception('Login failed with status: ${response.statusCode}');
      }
    } catch (e) {
      // Get custom error message if available
      if (e is DioException && e.requestOptions.extra['customErrorMessage'] != null) {
        throw Exception(e.requestOptions.extra['customErrorMessage']);
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>?> getMe() async {
    try {
      final response = await _apiService.get('/auth/me');
      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Future<Map<String, dynamic>?> updateCompany(Map<String, dynamic> data) async {
    try {
      final response = await _apiService.put('/tenant/company', data: data);
      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<String> uploadLogo(String filePath) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
      });
      final response = await _apiService.post(
        '/tenant/company/logo-upload',
        data: formData,
      );
      if (response.statusCode == 200) {
        return response.data['logo_url'];
      }
      throw Exception('Failed to upload logo');
    } catch (e) {
      rethrow;
    }
  }
}
