import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/env.dart';
import 'auth_service.dart';

/// Central HTTP client that automatically includes the auth token in every request.
/// Use this for all authenticated API calls.
class ApiClient {
  ApiClient({
    http.Client? client,
    AuthService? authService,
  })  : _client = client ?? http.Client(),
        _authService = authService ?? AuthService();

  final http.Client _client;
  final AuthService _authService;

  /// Base URL for API requests.
  String get _baseUrl => Env.apiBaseUrl;

  /// Builds the full URI for a path (e.g. "users/auth" -> "http://.../api/users/auth").
  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final pathNormalized = path.startsWith('/') ? path.substring(1) : path;
    return Uri.parse('$_baseUrl$pathNormalized').replace(
      queryParameters: queryParameters,
    );
  }

  /// Returns headers with Authorization: Bearer <token>.
  /// Throws if not authenticated.
  Future<Map<String, String>> _headers({
    Map<String, String>? extra,
    bool includeAuth = true,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (includeAuth) {
      final token = await _authService.getToken();
      if (token == null || token.isEmpty) {
        throw ApiClientException('Not authenticated. Please sign in first.');
      }
      headers['Authorization'] = 'Bearer $token';
    }

    if (extra != null) {
      headers.addAll(extra);
    }
    return headers;
  }

  Never _handleError(int statusCode, String body) {
    if (statusCode == 401) {
      _authService.clearToken();
    }
    throw ApiClientException('Request failed ($statusCode): $body');
  }

  /// GET request with auth token.
  Future<http.Response> get(
    String path, {
    Map<String, String>? queryParameters,
    bool requireAuth = true,
  }) async {
    final uri = _uri(path, queryParameters);
    final headers = await _headers(includeAuth: requireAuth);

    final response = await _client.get(uri, headers: headers);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    }
    _handleError(response.statusCode, response.body);
  }

  /// POST request with auth token.
  Future<http.Response> post(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
    bool requireAuth = true,
  }) async {
    final uri = _uri(path, queryParameters);
    final headers = await _headers(includeAuth: requireAuth);

    final response = await _client.post(
      uri,
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    }
    _handleError(response.statusCode, response.body);
  }

  /// PUT request with auth token.
  Future<http.Response> put(
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
    bool requireAuth = true,
  }) async {
    final uri = _uri(path, queryParameters);
    final headers = await _headers(includeAuth: requireAuth);

    final response = await _client.put(
      uri,
      headers: headers,
      body: body != null ? jsonEncode(body) : null,
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    }
    _handleError(response.statusCode, response.body);
  }

  /// DELETE request with auth token.
  Future<http.Response> delete(
    String path, {
    Map<String, String>? queryParameters,
    bool requireAuth = true,
  }) async {
    final uri = _uri(path, queryParameters);
    final headers = await _headers(includeAuth: requireAuth);

    final response = await _client.delete(uri, headers: headers);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    }
    _handleError(response.statusCode, response.body);
  }
}

/// Exception thrown by [ApiClient] on request failure or when not authenticated.
class ApiClientException implements Exception {
  ApiClientException(this.message);
  final String message;
  @override
  String toString() => 'ApiClientException: $message';
}
