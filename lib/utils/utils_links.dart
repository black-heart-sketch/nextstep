import 'dart:io';
import 'package:flutter/foundation.dart';

class NetworkService {
  static String? _cachedBaseUrl;
  static const int _port = 4000;
  
  /// Detects the local IP address for development
  static Future<String> _getLocalIpAddress() async {
    if (kIsWeb) {
      // For web, use localhost
      return 'localhost';
    }

    try {
      // Get all network interfaces
      final interfaces = await NetworkInterface.list(
        includeLinkLocal: false,
        type: InternetAddressType.IPv4,
      );
      
      // Priority order for interface selection
      const preferredPrefixes = [
        '192.168.', // Most common home networks
        '10.',      // Corporate networks
        '172.',     // Private networks
      ];
      
      // Find preferred network interfaces first
      for (String prefix in preferredPrefixes) {
        for (var interface in interfaces) {
          // Skip loopback and docker interfaces
          if (_shouldSkipInterface(interface.name)) continue;
          
          for (var addr in interface.addresses) {
            if (!addr.isLoopback && 
                addr.type == InternetAddressType.IPv4 &&
                addr.address.startsWith(prefix)) {
              debugPrint('Selected IP: ${addr.address} from interface: ${interface.name}');
              return addr.address;
            }
          }
        }
      }
      
      // Fallback: use any valid non-loopback IPv4 address
      for (var interface in interfaces) {
        if (_shouldSkipInterface(interface.name)) continue;
        
        for (var addr in interface.addresses) {
          if (!addr.isLoopback && addr.type == InternetAddressType.IPv4) {
            debugPrint('Fallback IP: ${addr.address} from interface: ${interface.name}');
            return addr.address;
          }
        }
      }
    } catch (e) {
      debugPrint('Error getting local IP: $e');
    }

    // Final fallback
    debugPrint('Using localhost fallback');
    return '127.0.0.1';
  }
  
  /// Check if interface should be skipped
  static bool _shouldSkipInterface(String interfaceName) {
    final skipPatterns = [
      'lo',        // Loopback
      'docker',    // Docker interfaces
      'br-',       // Bridge interfaces
      'veth',      // Virtual ethernet
      'vmnet',     // VMware interfaces
      'vbox',      // VirtualBox interfaces
    ];
    
    final lowerName = interfaceName.toLowerCase();
    return skipPatterns.any((pattern) => lowerName.contains(pattern));
  }

  /// Initialize and cache the base URL
  static Future<void> initialize() async {
    try {
      final ip = await _getLocalIpAddress();
      _cachedBaseUrl = 'http://$ip:$_port';
      debugPrint('API Base URL initialized: $_cachedBaseUrl');
    } catch (e) {
      debugPrint('Failed to initialize base URL: $e');
      _cachedBaseUrl = 'http://localhost:$_port';
    }
  }

  /// Get the base URL for API requests
  static Future<String> getApiBaseUrl() async {
    if (_cachedBaseUrl == null) {
      await initialize();
    }
    return _cachedBaseUrl!;
  }

  /// Force refresh the base URL (useful when network changes)
  static Future<String> refreshApiBaseUrl() async {
    _cachedBaseUrl = null;
    return await getApiBaseUrl();
  }
  
  /// Get base URL synchronously (returns cached version or default)
  static String getApiBaseUrlSync() {
    return _cachedBaseUrl ?? 'http://localhost:$_port';
  }
  
  /// Check if the current base URL is accessible
  static Future<bool> isBaseUrlAccessible({Duration timeout = const Duration(seconds: 5)}) async {
    try {
      final baseUrl = await getApiBaseUrl();
      final client = HttpClient();
      client.connectionTimeout = timeout;
      
      final uri = Uri.parse('$baseUrl/health'); // Adjust endpoint as needed
      final request = await client.getUrl(uri);
      final response = await request.close();
      
      client.close();
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Base URL not accessible: $e');
      return false;
    }
  }
}