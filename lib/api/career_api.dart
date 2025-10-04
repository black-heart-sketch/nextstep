import 'dart:convert';
import 'package:http/http.dart' as http;

class CareerTrend {
  final String fieldName;
  final String demandLevel;
  final String salaryRange;
  final String growthRate;
  final List<String> inDemandSkills;
  final List<String> relevantIndustries;

  CareerTrend({
    required this.fieldName,
    required this.demandLevel,
    required this.salaryRange,
    required this.growthRate,
    this.inDemandSkills = const [],
    this.relevantIndustries = const [],
  });

  factory CareerTrend.fromJson(Map<String, dynamic> json) {
    return CareerTrend(
      fieldName: json['fieldName'] as String,
      demandLevel: json['demandLevel'] as String,
      salaryRange: json['salaryRange'] as String,
      growthRate: json['growthRate'] as String,
      inDemandSkills: List<String>.from(json['inDemandSkills'] ?? []),
      relevantIndustries: List<String>.from(json['relevantIndustries'] ?? []),
    );
  }
}

class CareerApi {
  final String baseUrl;
  final http.Client client;

  CareerApi({required this.baseUrl, http.Client? client}) : client = client ?? http.Client();

  Uri _uri(String path, [Map<String, dynamic>? queryParams]) {
    final uri = Uri.parse('$baseUrl$path');
    if (queryParams == null) return uri;
    return uri.replace(queryParameters: queryParams.map((k, v) => MapEntry(k, v.toString())));
  }

  Future<CareerTrend> getCareerOutlook(String fieldName) async {
    final res = await client.get(_uri('/careers/$fieldName'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load career outlook: ${res.statusCode}');
    }
    return CareerTrend.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }
} 