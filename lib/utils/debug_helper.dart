import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';

class DebugHelper {
  static Future<void> logDeviceInfo() async {
    if (!kDebugMode) return;
    
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final deviceInfo = DeviceInfoPlugin();
      
      String deviceDetails = '';
      
      if (kIsWeb) {
        final webInfo = await deviceInfo.webBrowserInfo;
        deviceDetails = '''
Web Browser Info:
  Browser: ${webInfo.browserName.name}
  Platform: ${webInfo.platform ?? 'Unknown'}
  User Agent: ${webInfo.userAgent ?? 'Unknown'}
  App Version: ${packageInfo.version}
        ''';
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        final androidInfo = await deviceInfo.androidInfo;
        deviceDetails = '''
Android Device Info:
  Model: ${androidInfo.model}
  Manufacturer: ${androidInfo.manufacturer}
  Android Version: ${androidInfo.version.release}
  SDK Version: ${androidInfo.version.sdkInt}
  App Version: ${packageInfo.version}
  Build Number: ${packageInfo.buildNumber}
        ''';
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosInfo = await deviceInfo.iosInfo;
        deviceDetails = '''
iOS Device Info:
  Model: ${iosInfo.model}
  System Version: ${iosInfo.systemVersion}
  App Version: ${packageInfo.version}
  Build Number: ${packageInfo.buildNumber}
        ''';
      }
      
      print('📱 $deviceDetails');
    } catch (e) {
      print('❌ Error getting device info: $e');
    }
  }
  
  static void logNetworkRequest(String method, String url, Map<String, dynamic>? data, Map<String, String>? headers) {
    if (kDebugMode) {
      print('\n🌐 === NETWORK REQUEST ===');
      print('Method: $method');
      print('URL: $url');
      print('Headers: $headers');
      print('Data: $data');
      print('========================\n');
    }
  }
  
  static void logNetworkResponse(int statusCode, dynamic data) {
    if (kDebugMode) {
      print('\n📥 === NETWORK RESPONSE ===');
      print('Status Code: $statusCode');
      print('Data: $data');
      print('=========================\n');
    }
  }
}
