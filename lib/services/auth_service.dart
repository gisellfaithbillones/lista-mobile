import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/env.dart';

/// Service responsible for authentication‑related API calls.
class AuthService {
  AuthService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// POST {{API_URL}}/auth/sign-in
  ///
  /// Body:
  /// {
  ///   "identifier": "customer@lysta.io",
  ///   "password": "@password1!"
  /// }
  Future<Map<String, dynamic>> signIn({
    required String identifier,
    required String password,
  }) async {
    final uri = Uri.parse('${Env.apiBaseUrl}auth/sign-in');

    final response = await _client.post(
      uri,
      headers: <String, String>{
        'Content-Type': 'application/json',
      },
      body: jsonEncode(<String, String>{
        'identifier': identifier,
        'password': password,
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
      'Sign-in failed (${response.statusCode}): ${response.body}',
    );
  }

}

