import 'package:dio/dio.dart';
import '../models/background_check_model.dart';
import 'api_client.dart';

class BackgroundCheckService {
  final Dio _dio = ApiClient().dio;

  Future<BackgroundCheckRequestModel> createRequest({
    required String targetUserId,
    String? experienceId,
  }) async {
    try {
      final response = await _dio.post('background-checks', data: {
        'targetUserId': targetUserId,
        if (experienceId != null) 'experienceId': experienceId,
      });
      return BackgroundCheckRequestModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<BackgroundCheckRequestModel>> getIncomingRequests() async {
    try {
      final response = await _dio
          .get('background-checks', queryParameters: {'type': 'incoming'});
      final List<dynamic> list = response.data is List
          ? response.data
          : response.data['requests'] ?? [];
      return list.map((e) => BackgroundCheckRequestModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<BackgroundCheckRequestModel> submitResponse(
      String requestId, Map<String, String> details) async {
    try {
      final response = await _dio.patch('background-checks/$requestId/respond',
          data: details);
      return BackgroundCheckRequestModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<BackgroundCheckRequestModel> getRequestById(String id) async {
    try {
      final response = await _dio.get('background-checks/$id');
      return BackgroundCheckRequestModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}
