import 'dart:convert';

import 'api_client.dart';

/// Service responsible for user‑related API calls (creation, profile, etc.).
class UserService {
  UserService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// POST {{API_URL}}/users/sign-up (no auth required).
  Future<Map<String, dynamic>> signUpCustomer({
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required int cityId,
    required String password,
  }) async {
    final response = await _apiClient.post(
      'users/sign-up',
      body: <String, dynamic>{
        'firstName': firstName,
        'lastName': lastName,
        'phoneNumber': phoneNumber,
        'cityId': cityId,
        'password': password,
        'role': 'customer',
      },
      requireAuth: false,
    );

    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return <String, dynamic>{'data': decoded};
  }

  /// GET {{API_URL}}/users/auth?includeAccessControl=true
  ///
  /// Fetches the authenticated user's profile details.
  Future<Map<String, dynamic>> getProfile() async {
    final response = await _apiClient.get(
      'users/auth',
      queryParameters: {'includeAccessControl': 'true'},
    );

    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return <String, dynamic>{'data': decoded};
  }
}

