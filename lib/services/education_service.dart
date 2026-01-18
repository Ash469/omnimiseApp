import 'package:dio/dio.dart';
import '../models/education_model.dart';
import 'api_client.dart';

class EducationService {
  final Dio _dio = ApiClient().dio;

  Future<List<EducationModel>> getEducations() async {
    try {
      final response = await _dio.get('users/me/education');
      print('getEducations Response: ${response.data}'); // DEBUG LOG
      final List<dynamic> list = response.data is List
          ? response.data
          : response.data['education'] ?? [];
      return list.map((e) => EducationModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<EducationModel> addEducation(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('users/me/education', data: data);
      return EducationModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<EducationModel> updateEducation(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('users/me/education/$id', data: data);
      return EducationModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteEducation(String id) async {
    try {
      await _dio.delete('users/me/education/$id');
    } catch (e) {
      rethrow;
    }
  }
}
