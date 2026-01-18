import 'package:dio/dio.dart';
import '../models/public_profile_data.dart';
import 'api_client.dart';

class PublicProfileService {
  final Dio _dio = ApiClient().dio;

  Future<PublicProfileData> getPublicProfile(String identifier,
      {String? roleSlug}) async {
    try {
      final queryParams = <String, dynamic>{};
      if (roleSlug != null) {
        queryParams['roleSlug'] = roleSlug;
      }

      final response = await _dio.get(
        'public/portfolio/$identifier',
        queryParameters: queryParams,
      );

      return PublicProfileData.fromJson(response.data);
    } catch (e) {
      print('Get Public Profile Error: $e');
      rethrow;
    }
  }
}
