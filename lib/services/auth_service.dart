import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/env.dart';

/// Service responsible for authentication‑related API calls.
class AuthService {
  AuthService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const String _tokenKey = 'token';

  /// Get the stored authentication token.
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Save the authentication token.
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// Clear the authentication token (logout).
  Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  /// Check if user is authenticated (has a valid token).
  Future<bool> isAuthenticated() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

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

    final requestBody = <String, String>{
      'identifier': identifier,
      'password': password,
    };
    final body = jsonEncode(requestBody);

    final response = await _client.post(
      uri,
      headers: <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: body,
    );

    // Debug: Print response details
    print('Response status: ${response.statusCode}');
    print('Response body: ${response.body}');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      // Response body is JSON: {"token":"..."}
      try {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final token = decoded['token'] as String?;
        
        if (token != null && token.isNotEmpty) {
          await saveToken(token);
          return <String, dynamic>{'token': token};
        }
        throw Exception('Sign-in succeeded but token field is missing or empty');
      } catch (e) {
        // Fallback: try to parse as plain string if JSON parsing fails
        final token = response.body.trim();
        if (token.isNotEmpty && !token.startsWith('{')) {
          await saveToken(token);
          return <String, dynamic>{'token': token};
        }
        throw Exception('Failed to parse token from response: $e');
      }
    }

    throw Exception(
      'Sign-in failed (${response.statusCode}): ${response.body}',
    );
  }

  /// Logout: Clear the stored token.
  Future<void> logout() async {
    await clearToken();
  }
}

