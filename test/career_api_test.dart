import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nextstep/api/career_api.dart';

void main() {
  group('CareerApi', () {
    final mockCareer = {
      'fieldName': 'Software Engineering',
      'demandLevel': 'high',
      'salaryRange': '\$80,000 - \$150,000',
      'growthRate': '20%+',
      'inDemandSkills': ['Python', 'Cloud', 'AI'],
      'relevantIndustries': ['Tech', 'Finance'],
    };

    MockClient makeMockClient(Future<http.Response> Function(http.Request) handler) => MockClient(handler);

    test('getCareerOutlook returns CareerTrend', () async {
      final client = makeMockClient((req) async => http.Response(jsonEncode(mockCareer), 200));
      final api = CareerApi(baseUrl: 'http://localhost:4000', client: client);

      final result = await api.getCareerOutlook('Software Engineering');

      expect(result.fieldName, 'Software Engineering');
      expect(result.demandLevel, 'high');
    });

    test('getCareerOutlook throws Exception on 404', () async {
      final client = makeMockClient((req) async => http.Response('Not Found', 404));
      final api = CareerApi(baseUrl: 'http://localhost:4000', client: client);

      expect(() => api.getCareerOutlook('non_existent_field'), throwsA(isA<Exception>()));
    });
  });
} 