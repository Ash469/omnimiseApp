import 'package:dio/dio.dart';
import '../models/org_membership_model.dart';
import '../models/organization_model.dart';
import 'api_client.dart';

class OrganizationService {
  final Dio _dio = ApiClient().dio;

  Future<OrganizationModel> createOrganization(
      Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('organizations', data: data);
      return OrganizationModel.fromJson(response.data['organization']);
    } on DioException catch (e) {
      if (e.response?.statusCode == 400 &&
          e.response?.data['error'] == 'URL handle taken') {
        throw Exception('URL handle taken');
      }
      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  Future<OrganizationModel> getOrganization(String id) async {
    try {
      final response = await _dio.get('organizations/$id');
      return OrganizationModel.fromJson(
          response.data['organization'] ?? response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<OrganizationModel> updateOrganization(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('organizations/$id', data: data);
      return OrganizationModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<OrganizationModel>> getMyOrganizations() async {
    try {
      final response = await _dio.get('users/me/organizations');
      final List<dynamic> list = response.data is List ? response.data : [];
      return list.map((e) => OrganizationModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<OrgMembershipModel>> getOrganizationMembers(String orgId) async {
    try {
      final response = await _dio.get('organizations/$orgId/roles');
      final List<dynamic> list = response.data is List ? response.data : [];
      return list.map((e) => OrgMembershipModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> addMember(String orgId, String email, String role) async {
    try {
      await _dio.post('organizations/$orgId/roles', data: {
        'email': email,
        'role': role,
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> removeMember(String orgId, String membershipId) async {
    try {
      await _dio.delete(
        'organizations/$orgId/roles',
        queryParameters: {'membershipId': membershipId},
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<dynamic>> getVerificationRequests(String orgId) async {
    try {
      final response =
          await _dio.get('organizations/$orgId/verification-requests');
      return response.data is List ? response.data : [];
      // Note: Ideally map to a VerificationRequestModel if available
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getAnalytics(String orgId) async {
    try {
      final response = await _dio.get('organizations/$orgId/analytics');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getFollowStatus(String orgId) async {
    try {
      final response = await _dio.get('organizations/$orgId/follow');
      return response.data;
    } catch (e) {
      print('Error checking follow status: $e');
      // Return default guest status on error or 401
      return {'isFollowing': false, 'role': 'guest'};
    }
  }

  Future<void> toggleFollow(String orgId) async {
    try {
      await _dio.post('organizations/$orgId/follow');
    } catch (e) {
      rethrow;
    }
  }

  Future<String> uploadLogo(dynamic file) async {
    try {
      String fileName = file.path.split('/').last;
      FormData formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path, filename: fileName),
      });

      final response = await _dio.post('upload', data: formData);
      return response.data['url'];
    } catch (e) {
      print('Upload Organization Logo Error: $e');
      rethrow;
    }
  }
}
