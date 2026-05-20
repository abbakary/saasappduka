class AppConstants {
  static const String appName = 'SaasApp';
  static const String apiBaseUrl = 'http://localhost:8000'; // Works for Web and Mobile testing
  static String getFullImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    return '$apiBaseUrl$path';
  }
  static const String currencySymbol = 'Tsh';
  static const String locale = 'sw_TZ';
}
