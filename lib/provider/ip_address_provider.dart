import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

/// Network state management using ChangeNotifier
class NetworkProvider extends ChangeNotifier {
  String? _cachedBaseUrl;
  String? _currentIp;
  bool _isInitialized = false;
  bool _isLoading = false;
  String? _error;
  
  static const int _port = 4000;

  // Getters
  String? get baseUrl => safeBaseUrl;
  String? get currentIp => _currentIp;
  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  /// Get base URL with fallback
  String get safeBaseUrl => 'http://10.232.248.35:$_port';

  /// Detects the local IP address for development
  Future<String> _getLocalIpAddress() async {
    if (kIsWeb) {
      return 'localhost';
    }

    try {
      final interfaces = await NetworkInterface.list(
        includeLinkLocal: false,
        type: InternetAddressType.IPv4,
      );
      
      const preferredPrefixes = [
        '192.168.',
        '10.',
        '172.',
      ];
      
      // Find preferred network interfaces first
      for (String prefix in preferredPrefixes) {
        for (var interface in interfaces) {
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
      throw Exception('Failed to get local IP: $e');
    }

    return '127.0.0.1';
  }
  
  /// Check if interface should be skipped
  bool _shouldSkipInterface(String interfaceName) {
    final skipPatterns = [
      'lo', 'docker', 'br-', 'veth', 'vmnet', 'vbox',
    ];
    
    final lowerName = interfaceName.toLowerCase();
    return skipPatterns.any((pattern) => lowerName.contains(pattern));
  }

  /// Initialize the network service
  Future<void> initialize() async {
    if (_isInitialized) return;
    final logger = Logger();
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final ip = await _getLocalIpAddress();
      _currentIp = ip;
      _cachedBaseUrl = 'http://$ip:$_port';
      _isInitialized = true;
      _error = null;
      logger.i('NetworkProvider initialized: $_cachedBaseUrl');
      debugPrint('NetworkProvider initialized: $_cachedBaseUrl');
    } catch (e) {
      _error = e.toString();
      _currentIp = 'localhost';
      _cachedBaseUrl = 'http://localhost:$_port';
      _isInitialized = true; // Still mark as initialized with fallback
      logger.e('NetworkProvider initialization failed: $e');
      debugPrint('NetworkProvider initialization failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh the IP address and base URL
  Future<void> refresh() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final ip = await _getLocalIpAddress();
      _currentIp = ip;
      _cachedBaseUrl = 'http://$ip:$_port';
      _error = null;
      
      debugPrint('NetworkProvider refreshed: $_cachedBaseUrl');
    } catch (e) {
      _error = e.toString();
      debugPrint('NetworkProvider refresh failed: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Check if the current base URL is accessible
  Future<bool> isBaseUrlAccessible({Duration timeout = const Duration(seconds: 5)}) async {
    if (_cachedBaseUrl == null) return false;
    
    try {
      final client = HttpClient();
      client.connectionTimeout = timeout;
      
      final uri = Uri.parse('$_cachedBaseUrl/health');
      final request = await client.getUrl(uri);
      final response = await request.close();
      
      client.close();
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Base URL not accessible: $e');
      return false;
    }
  }

  /// Reset the provider state
  void reset() {
    _cachedBaseUrl = null;
    _currentIp = null;
    _isInitialized = false;
    _isLoading = false;
    _error = null;
    notifyListeners();
  }
}

  String get safeBaseUrl => 'http://10.232.248.35:4000';
