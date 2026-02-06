import 'dart:convert';

import 'api_client.dart';

/// Service responsible for category-related API calls.
class CategoryService {
  CategoryService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// GET {{API_URL}}/categories/all
  ///
  /// Fetches all categories. Requires authentication.
  /// Response: List of category objects with id, name, description, etc.
  Future<List<Map<String, dynamic>>> getAllCategories() async {
    final response = await _apiClient.get('categories/all');

    final decoded = jsonDecode(response.body);
    if (decoded is List) {
      return decoded.cast<Map<String, dynamic>>();
    }
    throw ApiClientException('Unexpected response format: expected List');
  }
}
