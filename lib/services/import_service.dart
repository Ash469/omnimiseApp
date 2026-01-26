import 'package:dio/dio.dart';
import 'api_client.dart';

class ImportService {
  final Dio _dio = ApiClient().dio;

  // Fetch GitHub Repositories
  Future<List<dynamic>> fetchGithubRepos() async {
    try {
      final response = await _dio.get('integrations/github/repos');
      if (response.statusCode == 200 && response.data != null) {
        return response.data['repos'] as List<dynamic>;
      } else {
        throw 'Failed to load GitHub repositories';
      }
    } catch (e) {
      if (e is DioException) {
        final errorMessage = e.response?.data?['error'] ?? e.message;
        throw 'GitHub Error: $errorMessage';
      }
      rethrow;
    }
  }

  // Fetch Dribbble Shots
  Future<List<dynamic>> fetchDribbbleShots() async {
    try {
      final response = await _dio.get('integrations/dribbble/shots');
      if (response.statusCode == 200 && response.data != null) {
        return response.data['shots'] as List<dynamic>;
      } else {
        throw 'Failed to load Dribbble shots';
      }
    } catch (e) {
      if (e is DioException) {
        final errorMessage = e.response?.data?['error'] ?? e.message;
        throw 'Dribbble Error: $errorMessage';
      }
      rethrow;
    }
  }
}
