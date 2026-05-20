import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../utils/constants.dart';

class ApiService {
  late Dio _dio;
  
  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.apiBaseUrl,
      connectTimeout: const Duration(seconds: 15), // Increased timeout
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      validateStatus: (status) => status != null && status < 500, // Don't throw for 4xx errors
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // Log request details
        if (kDebugMode) {
          print('🚀 API Request: ${options.method} ${options.uri}');
          print('📤 Headers: ${options.headers}');
          print('📦 Data: ${options.data}');
        }
        
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString('auth_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        
        if (kDebugMode) {
          print('🔐 Auth Header: ${options.headers['Authorization']}');
        }
        
        return handler.next(options);
      },
      onResponse: (response, handler) {
        // Log response details
        if (kDebugMode) {
          print('✅ API Response: ${response.statusCode} ${response.requestOptions.uri}');
          print('📥 Response Data: ${response.data}');
        }
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        // Log detailed error information
        if (kDebugMode) {
          print('❌ API Error: ${e.type}');
          print('📍 URL: ${e.requestOptions.uri}');
          print('📤 Request Data: ${e.requestOptions.data}');
          print('📤 Request Headers: ${e.requestOptions.headers}');
          print('📥 Response: ${e.response?.data}');
          print('📥 Status Code: ${e.response?.statusCode}');
          print('💬 Message: ${e.message}');
        }
        
        // Create more detailed error
        String errorMessage = 'Network error occurred';
        
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout) {
          errorMessage = 'Connection timeout. Please check your internet connection.';
        } else if (e.type == DioExceptionType.connectionError) {
          errorMessage = 'No internet connection. Please check your network.';
        } else if (e.type == DioExceptionType.badResponse) {
          final statusCode = e.response?.statusCode;
          final responseData = e.response?.data;
          
          if (statusCode == 401) {
            errorMessage = 'Invalid email or password';
          } else if (statusCode == 403) {
            errorMessage = 'Access forbidden. You may not have permission to access this resource.';
          } else if (statusCode == 404) {
            errorMessage = 'The requested resource was not found';
          } else if (statusCode == 500) {
            errorMessage = 'Server error. Please try again later.';
          } else if (responseData is Map && responseData['detail'] != null) {
            errorMessage = responseData['detail'].toString();
          } else {
            errorMessage = 'HTTP Error $statusCode: ${responseData?.toString() ?? "Unknown error"}';
          }
        } else if (e.type == DioExceptionType.unknown && e.message?.contains('Certificate') == true) {
          errorMessage = 'SSL Certificate error. The server certificate may not be trusted.';
        }
        
        // Store detailed error for debugging
        e.requestOptions.extra['customErrorMessage'] = errorMessage;
        
        return handler.next(e);
      },
    ));
  }

  Dio get dio => _dio;

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    return await _dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(String path, {dynamic data}) async {
    return await _dio.post(path, data: data);
  }

  Future<Response> put(String path, {dynamic data}) async {
    return await _dio.put(path, data: data);
  }

  Future<Response> patch(String path, {dynamic data}) async {
    return await _dio.patch(path, data: data);
  }

  Future<Response> delete(String path) async {
    return await _dio.delete(path);
  }
}
