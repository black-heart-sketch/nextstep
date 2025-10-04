import 'dart:convert';
import 'package:http/http.dart' as http;

class NetworkService {
  final String baseUrl;
  final Map<String, String> defaultHeaders;

  NetworkService({required this.baseUrl, Map<String, String>? headers})
      : defaultHeaders = headers ?? {};

  // Generic GET request
  Future<dynamic> get(String endpoint, {Map<String, String>? headers}) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/$endpoint'),
        headers: {...defaultHeaders, ...?headers},
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Generic POST request
  Future<dynamic> post(String endpoint, dynamic body, {Map<String, String>? headers}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/$endpoint'),
        headers: {
          'Content-Type': 'application/json',
          ...defaultHeaders,
          ...?headers,
        },
        body: jsonEncode(body),
      );
      return _handleResponse(response);
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Handle HTTP response
  dynamic _handleResponse(http.Response response) {
    final responseBody = jsonDecode(response.body);
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return responseBody;
    } else {
      throw Exception(
        'Request failed with status: ${response.statusCode}. ${responseBody.toString()}',
      );
    }
  }
}
