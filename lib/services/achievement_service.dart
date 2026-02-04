import 'package:dio/dio.dart';
import '../models/Achievement_model.dart';
import 'api_client.dart';

class AchievementService {
  final Dio _dio = ApiClient().dio;

  Future<List<AchievementModel>> getAchievements() async {
    try {
      final response = await _dio.get('users/me/achievements');
      final List<dynamic> list = response.data is List
          ? response.data
          : response.data['achievements'] ?? [];
      return list.map((e) => AchievementModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<AchievementModel> addAchievement(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('users/me/achievements', data: data);
      return AchievementModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<AchievementModel> updateAchievement(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('users/me/achievements/$id', data: data);
      return AchievementModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteAchievement(String id) async {
    try {
      await _dio.delete('users/me/achievements/$id');
    } catch (e) {
      rethrow;
    }
  }
}
