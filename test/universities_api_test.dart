import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nextstep/api/universities_api.dart';

void main() {
  group('UniversitiesApi', () {
    final mockUniversities = [
      {'_id': '1', 'name': 'Uni A', 'location': 'City X', 'tuition': 10000},
      {'_id': '2', 'name': 'Uni B', 'location': 'City Y', 'tuition': 20000},
      {'_id': '3', 'name': 'Uni C', 'location': 'City X', 'tuition': 15000},
    ];

    MockClient makeMockClient(Future<http.Response> Function(http.Request) handler) => MockClient(handler);

    test('getUniversities returns PaginatedUniversities', () async {
      final client = makeMockClient((req) async {
        expect(req.url.path, '/universities');
        expect(req.url.queryParameters['page'], '1');
        expect(req.url.queryParameters['limit'], '10');
        return http.Response(jsonEncode({
          'docs': mockUniversities,
          'totalDocs': 3,
          'limit': 10,
          'page': 1,
          'totalPages': 1,
          'pagingCounter': 1,
          'hasPrevPage': false,
          'hasNextPage': false,
        }), 200);
      });
      final api = UniversitiesApi(baseUrl: 'http://localhost:4000', client: client);

      final result = await api.getUniversities();

      expect(result.docs.length, 3);
      expect(result.docs[0].name, 'Uni A');
      expect(result.totalDocs, 3);
    });

    test('getUniversities handles filters', () async {
      final client = makeMockClient((req) async {
        expect(req.url.path, '/universities');
        expect(req.url.queryParameters['search'], 'Uni A');
        expect(req.url.queryParameters['location'], 'City X');
        expect(req.url.queryParameters['minTuition'], '10000.0');
        expect(req.url.queryParameters['maxTuition'], '15000.0');
        return http.Response(jsonEncode({
          'docs': [mockUniversities[0]],
          'totalDocs': 1,
          'limit': 10,
          'page': 1,
          'totalPages': 1,
          'pagingCounter': 1,
          'hasPrevPage': false,
          'hasNextPage': false,
        }), 200);
      });
      final api = UniversitiesApi(baseUrl: 'http://localhost:4000', client: client);

      final result = await api.getUniversities(
        search: 'Uni A',
        location: 'City X',
        minTuition: 10000,
        maxTuition: 15000,
      );

      expect(result.docs.length, 1);
      expect(result.docs[0].name, 'Uni A');
    });

    test('getUniversity returns a single University', () async {
      final client = makeMockClient((req) async {
        expect(req.url.path, '/universities/1');
        return http.Response(jsonEncode(mockUniversities[0]), 200);
      });
      final api = UniversitiesApi(baseUrl: 'http://localhost:4000', client: client);

      final result = await api.getUniversity('1');

      expect(result.name, 'Uni A');
    });

    test('getUniversity throws Exception on 404', () async {
      final client = makeMockClient((req) async {
        return http.Response('Not Found', 404);
      });
      final api = UniversitiesApi(baseUrl: 'http://localhost:4000', client: client);

      expect(() => api.getUniversity('non_existent_id'), throwsA(isA<Exception>()));
    });
  });
} 