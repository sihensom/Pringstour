import 'dart:io';
import 'package:flutter/foundation.dart';

class NetworkUtils {
  // Get local IP address for development
  static Future<String> getLocalIpAddress() async {
    try {
      // For web platform, return localhost
      if (kIsWeb) {
        return 'localhost';
      }

      // For Android/iOS, get the actual local IP
      final interfaces = await NetworkInterface.list(
        includeLoopback: false,
        type: InternetAddressType.IPv4,
      );

      // Prioritize WiFi interfaces
      for (var interface in interfaces) {
        if (interface.name.toLowerCase().contains('wlan') ||
            interface.name.toLowerCase().contains('wifi') ||
            interface.name.toLowerCase().contains('ap')) {
          for (var addr in interface.addresses) {
            if (addr.type == InternetAddressType.IPv4 && 
                !addr.isLoopback &&
                addr.address.startsWith('192.168.')) {
              return addr.address;
            }
          }
        }
      }

      // Fallback to any available IPv4 address
      for (var interface in interfaces) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && 
              !addr.isLoopback &&
              !addr.address.startsWith('169.254.')) { // Skip APIPA addresses
            return addr.address;
          }
        }
      }

      // If no IP found, return localhost
      return '127.0.0.1';
    } catch (e) {
      // Fallback to localhost if any error occurs
      return '127.0.0.1';
    }
  }

  // Check if device is connected to local network
  static Future<bool> isOnLocalNetwork() async {
    try {
      final ip = await getLocalIpAddress();
      return ip != '127.0.0.1' && ip != 'localhost';
    } catch (e) {
      return false;
    }
  }

  // Generate API URL based on current network environment
  static Future<String> getApiBaseUrl() async {
    const String baseUrl = 'http://localhost:3000';
    
    // For web platform, use localhost
    if (kIsWeb) {
      return baseUrl;
    }

    try {
      // Check if we're on local network
      final isLocal = await isOnLocalNetwork();
      
      if (isLocal) {
        final localIp = await getLocalIpAddress();
        return 'http://$localIp:3000';
      }
      
      return baseUrl;
    } catch (e) {
      return baseUrl;
    }
  }

  // Generate ngrok URL for external testing
  static String getNgrokUrl(String ngrokSubdomain) {
    return 'https://$ngrokSubdomain.ngrok.io';
  }

  // Network connectivity check
  static Future<bool> checkNetworkConnectivity() async {
    try {
      // Try to lookup a reliable host
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    }
  }

  // Get network type information
  static Future<Map<String, dynamic>> getNetworkInfo() async {
    try {
      final ip = await getLocalIpAddress();
      final interfaces = await NetworkInterface.list();
      
      return {
        'localIp': ip,
        'interfaces': interfaces.map((interface) => {
          'name': interface.name,
          'addresses': interface.addresses.map((addr) => addr.address).toList(),
        }).toList(),
        'isLocalNetwork': ip != '127.0.0.1',
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      return {
        'localIp': '127.0.0.1',
        'interfaces': [],
        'isLocalNetwork': false,
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }
}