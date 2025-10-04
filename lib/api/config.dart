
/// Base URL for the API.
const String apiBaseUrl = 'http://localhost:4000/api/v1';

/// URL for health check endpoint
String healthUrl() => '$apiBaseUrl/health';

/// URL for universities endpoint
String universitiesUrl() => '$apiBaseUrl/universities';