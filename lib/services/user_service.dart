import 'package:dio/dio.dart';
import '../models/user_model.dart';
import 'api_client.dart';

class UserService {
  final Dio _dio = ApiClient().dio;

  Future<UserModel> getMe() async {
    try {
      final response = await _dio.get('users/me');
      print('getMe Response: ${response.data}'); // DEBUG LOG
      return UserModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel> updateMe(Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('users/me', data: data);
      return UserModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> globalSearch(String query) async {
    try {
      if (query.length < 2) return [];
      final response = await _dio.get('search', queryParameters: {'q': query});
      if (response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      print('Global Search Error: $e');
      return [];
    }
  }

  Future<List<UserModel>> searchUsers(String query) async {
    try {
      final response =
          await _dio.get('users/search', queryParameters: {'q': query});
      final List<dynamic> list =
          response.data is List ? response.data : response.data['users'] ?? [];
      return list.map((e) => UserModel.fromJson(e)).toList();
    } catch (e) {
      print('Search Users Error: $e');
      return [];
    }
  }
}
