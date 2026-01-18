import 'package:dio/dio.dart';
import '../models/project_model.dart';
import 'api_client.dart';

class ProjectService {
  final Dio _dio = ApiClient().dio;

  Future<List<ProjectModel>> getProjects() async {
    try {
      final response = await _dio.get('users/me/projects');
      print('getProjects Response: ${response.data}'); // DEBUG LOG
      final List<dynamic> list = response.data is List
          ? response.data
          : response.data['projects'] ?? [];
      return list.map((e) => ProjectModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<ProjectModel> addProject(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('users/me/projects', data: data);
      return ProjectModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<ProjectModel> updateProject(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('users/me/projects/$id', data: data);
      return ProjectModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteProject(String id) async {
    try {
      await _dio.delete('users/me/projects/$id');
    } catch (e) {
      rethrow;
    }
  }
}
