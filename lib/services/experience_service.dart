import 'package:dio/dio.dart';
import '../models/experience_model.dart';
import 'api_client.dart';

class ExperienceService {
  final Dio _dio = ApiClient().dio;

  Future<List<ExperienceModel>> getExperiences() async {
    try {
      final response = await _dio.get('users/me/experience');
      print('getExperiences Response: ${response.data}'); // DEBUG LOG
      final List<dynamic> list = response.data is List
          ? response.data
          : response.data['experience'] ?? [];
      return list.map((e) => ExperienceModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<ExperienceModel> addExperience(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('users/me/experience', data: data);
      return ExperienceModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<ExperienceModel> updateExperience(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('users/me/experience/$id', data: data);
      return ExperienceModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteExperience(String id) async {
    try {
      await _dio.delete('users/me/experience/$id');
    } catch (e) {
      rethrow;
    }
  }
}
