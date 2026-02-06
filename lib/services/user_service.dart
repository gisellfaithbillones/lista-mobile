import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/env.dart';
import 'auth_service.dart';

/// Service responsible for user‑related API calls (creation, profile, etc.).
class UserService {
  UserService({
    http.Client? client,
    AuthService? authService,
  })  : _client = client ?? http.Client(),
        _authService = authService ?? AuthService();

  final http.Client _client;
  final AuthService _authService;

  /// POST {{API_URL}}/users/sign-up
  ///
  /// Customer signup body:
  /// {
  ///   "firstName": "John",
  ///   "lastName": "Doe",
  ///   "phoneNumber": "09123456789",
  ///   "cityId": 1,
  ///   "password": "12345678",
  ///   "role": "customer"
  /// }
  Future<Map<String, dynamic>> signUpCustomer({
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required int cityId,
    required String password,
  }) async {
    final uri = Uri.parse('${Env.apiBaseUrl}users/sign-up');

    final response = await _client.post(
      uri,
      headers: <String, String>{
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, dynamic>{
        'firstName': firstName,
        'lastName': lastName,
        'phoneNumber': phoneNumber,
        'cityId': cityId,
        'password': password,
        'role': 'customer',
      }),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return <String, dynamic>{'data': decoded};
    }

    throw Exception(
      'Customer sign-up failed (${response.statusCode}): ${response.body}',
    );
  }

  /// GET {{API_URL}}/users/auth?includeAccessControl=true
  ///
  /// Fetches the authenticated user's profile details.
  /// Requires authentication token in Authorization header.
  Future<Map<String, dynamic>> getProfile() async {
    final token = await _authService.getToken();
    if (token == null || token.isEmpty) {
      throw Exception('Not authenticated. Please sign in first.');
    }

    final uri = Uri.parse('${Env.apiBaseUrl}users/auth').replace(
      queryParameters: {'includeAccessControl': 'true'},
    );

    final response = await _client.get(
      uri,
      headers: <String, String>{
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return <String, dynamic>{'data': decoded};
    }

    // If unauthorized, clear token
    if (response.statusCode == 401) {
      await _authService.clearToken();
    }

    throw Exception(
      'Failed to fetch profile (${response.statusCode}): ${response.body}',
    );
  }
}

