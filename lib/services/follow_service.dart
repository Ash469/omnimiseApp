import 'package:dio/dio.dart';
import 'api_client.dart';

class FollowService {
  final Dio _dio = ApiClient().dio;

  Future<Map<String, dynamic>> getFollowStatus(
      String targetId, String targetType) async {
    try {
      final response = await _dio.get(
        'follow',
        queryParameters: {
          'targetId': targetId,
          'targetType': targetType,
        },
      );
      return response.data;
    } catch (e) {
      print('Error getting follow status: $e');
      return {'isFollowing': false};
    }
  }

  Future<void> toggleFollow(String targetId,
      [String targetType = 'User']) async {
    try {
      await _dio.post(
        'follow',
        data: {
          'targetId': targetId,
          'targetType': targetType,
        },
      );
    } catch (e) {
      print('Error toggling follow: $e');
      rethrow;
    }
  }
}
