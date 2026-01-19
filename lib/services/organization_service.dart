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
}
