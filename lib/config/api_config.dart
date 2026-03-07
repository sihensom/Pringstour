// Configuration for API endpoints based on environment
import '../utils/network_utils.dart';

class ApiConfig {
  // Environment modes
  static const String development = 'development';
  static const String production = 'production';
  
  // Current environment (default to development)
  static String currentEnvironment = development;
  
  // Base URLs for different environments
  static const Map<String, String> baseUrls = {
    development: 'http://localhost:3000/api',
    production: 'https://your-production-domain.com/api',
  };
  
  // Ngrok configuration (for mobile testing)
  static String ngrokUrl = '';
  
  // Dynamic local IP for development
  static String dynamicLocalIp = 'localhost';
  
  // Get base URL based on current environment with dynamic IP detection
  static Future<String> get baseUrl async {
    if (currentEnvironment == development) {
      if (ngrokUrl.isNotEmpty) {
        return 'https://$ngrokUrl/api';
      }
      
      // Use dynamic IP detection for local development
      try {
        dynamicLocalIp = await NetworkUtils.getLocalIpAddress();
        return 'http://$dynamicLocalIp:3000/api';
      } catch (e) {
        return baseUrls[development]!;
      }
    }
    return baseUrls[currentEnvironment] ?? baseUrls[development]!;
  }
  
  // Check if using ngrok
  static bool get isUsingNgrok => currentEnvironment == development && ngrokUrl.isNotEmpty;
  
  // Set ngrok URL
  static void setNgrokUrl(String url) {
    ngrokUrl = url.replaceAll('https://', '').replaceAll('http://', '').split('/')[0];
  }
  
  // Switch environment
  static void setEnvironment(String env) {
    if (env == development || env == production) {
      currentEnvironment = env;
    }
  }
}