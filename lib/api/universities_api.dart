import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'user_db/user_class.dart';

class University {
  final String id;
  final String name;
  final String location;
  final double tuition;
  final List<String> requirements;
  final List<String> scholarships;
  final List<String> deadlines;
  User? universityAdmin;

  University({
    required this.id,
    required this.name,
    required this.location,
    required this.tuition,
    this.requirements = const [],
    this.scholarships = const [],
    this.deadlines = const [],
    this.universityAdmin,
  });

  factory University.fromJson(Map<String, dynamic> json) {
    return University(
      id: json['_id'] as String,
      name: json['name'] as String,
      location: json['location'] as String,
      tuition: (json['tuition'] as num).toDouble(),
      requirements: List<String>.from(json['requirements'] ?? []),
      scholarships: List<String>.from(json['scholarships'] ?? []),
      deadlines: List<String>.from(json['deadlines'] ?? []),
      universityAdmin: json['universityAdmin'] == null ? null : User.fromJson(json['universityAdmin'] as Map<String, dynamic>),
    );
  }
}

class PaginatedUniversities {
  final List<University> docs;
  final int totalDocs;
  final int limit;
  final int page;
  final int totalPages;
  final int pagingCounter;
  final bool hasPrevPage;
  final bool hasNextPage;
  final int? prevPage;
  final int? nextPage;

  PaginatedUniversities({
    required this.docs,
    required this.totalDocs,
    required this.limit,
    required this.page,
    required this.totalPages,
    required this.pagingCounter,
    required this.hasPrevPage,
    required this.hasNextPage,
    this.prevPage,
    this.nextPage,
  });

  factory PaginatedUniversities.fromJson(Map<String, dynamic> json) {
    return PaginatedUniversities(
      docs: (json['docs'] as List).map((e) => University.fromJson(e as Map<String, dynamic>)).toList(),
      totalDocs: json['totalDocs'] as int,
      limit: json['limit'] as int,
      page: json['page'] as int,
      totalPages: json['totalPages'] as int,
      pagingCounter: json['pagingCounter'] as int,
      hasPrevPage: json['hasPrevPage'] as bool,
      hasNextPage: json['hasNextPage'] as bool,
      prevPage: json['prevPage'] as int?,
      nextPage: json['nextPage'] as int?,
    );
  }
}

class UniversitiesApi {
  final String baseUrl;
  final http.Client client;
  final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 50,
      colors: true,
      printEmojis: true,
    ),
  );

  UniversitiesApi({required this.baseUrl, http.Client? client}) : client = client ?? http.Client();
  

  Uri _uri(String path, [Map<String, dynamic>? queryParams]) {
    final uri = Uri.parse('$baseUrl$path');
    if (queryParams == null) return uri;
    return uri.replace(queryParameters: queryParams.map((k, v) => MapEntry(k, v.toString())));
  }

  Future<PaginatedUniversities> getUniversities({
    int page = 1,
    int limit = 10,
    String? search,
    String? location,
    double? minTuition,
    double? maxTuition,
  }) async {
    try {
      _logger.d('Fetching universities', );

      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
        if (search != null && search.isNotEmpty) 'search': search,
        if (location != null && location.isNotEmpty) 'location': location,
        if (minTuition != null) 'minTuition': minTuition,
        if (maxTuition != null) 'maxTuition': maxTuition,
      };

      final response = await client.get(
        _uri('/universities', queryParams),
        headers: {'Content-Type': 'application/json'},
      );

      _logger.i('Universities API response '+ response.body);

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);
        _logger.d('Universities data ${jsonEncode(jsonData)}');
        return PaginatedUniversities.fromJson(jsonData);
      } else {
        _logger.e('Failed to load universities',
          error: 'Status code: ${response.statusCode}',
          stackTrace: StackTrace.current,
        );
        throw Exception('Failed to load universities: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      _logger.e('Error fetching universities',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<University> getUniversity(String id) async {
    final res = await client.get(_uri('/universities/$id'));
    if (res.statusCode != 200) {
      throw Exception('Failed to load university: ${res.statusCode}');
    }
    return University.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }
} 