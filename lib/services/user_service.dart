import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/env.dart';

/// Service responsible for user‑related API calls (creation, profile, etc.).
class UserService {
  UserService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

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
}

