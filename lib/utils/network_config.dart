import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class NetworkConfig {
  static Dio createDioWithSSLFix() {
    final dio = Dio();
    
    // Fix for SSL certificate issues on Android
    if (!kDebugMode) {
      // In release mode, allow bad certificates for specific domains
      (dio.httpClientAdapter as DefaultHttpClientAdapter).onHttpClientCreate = (client) {
        client.badCertificateCallback = (cert, host, port) {
          // Allow your specific domain or all certificates (not recommended for production)
          return host == 'duka-saleapp.onrender.com' || true;
        };
        return client;
      };
    }
    
    return dio;
  }
  
  static void testConnection() async {
    try {
      final dio = createDioWithSSLFix();
      final response = await dio.get('https://duka-saleapp.onrender.com/');
      if (kDebugMode) {
        print('✅ Connection test successful: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Connection test failed: $e');
      }
    }
  }
}
