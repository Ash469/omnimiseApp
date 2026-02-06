import 'package:dio/dio.dart';
import '../models/certification_model.dart';
import 'api_client.dart';

class CertificationService {
  final Dio _dio = ApiClient().dio;

  Future<List<CertificationModel>> getCertifications() async {
    try {
      final response = await _dio.get('users/me/certifications');
      final List<dynamic> list = response.data is List
          ? response.data
          : response.data['certifications'] ?? [];
      return list.map((e) => CertificationModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<CertificationModel> addCertification(Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('users/me/certifications', data: data);
      return CertificationModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }



  Future<CertificationModel> updateCertification(
      String id, Map<String, dynamic> data) async {
    try {
      final response = await _dio.put('users/me/certifications/$id', data: data);
      return CertificationModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteCertification(String id) async {
    try {
      await _dio.delete('users/me/certifications/$id');
    } catch (e) {
      rethrow;
    }
  }
}
