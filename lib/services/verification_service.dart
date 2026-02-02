import 'package:dio/dio.dart';
import '../models/verification_request_model.dart';
import 'api_client.dart';

class VerificationService {
  final Dio _dio = ApiClient().dio;

  Future<VerificationRequestModel> getVerificationRequest(String id) async {
    try {
      final response = await _dio.get('verification-requests/$id');
      return VerificationRequestModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<VerificationRequestModel>> getVerificationRequests(
      {String type = 'incoming'}) async {
    try {
      final response =
          await _dio.get('verification-requests', queryParameters: {
        'type': type,
      });
      final List<dynamic> list = response.data is List
          ? response.data
          : response.data['requests'] ?? [];
      final result =
          list.map((e) => VerificationRequestModel.fromJson(e)).toList();
      return result;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<VerificationRequestModel>> getOrgVerificationRequests(
      String orgId) async {
    try {
      final response =
          await _dio.get('organizations/$orgId/verification-requests');
      final List<dynamic> list = response.data is List
          ? response.data
          : response.data['requests'] ?? [];
      return list.map((e) => VerificationRequestModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<VerificationRequestModel> createVerificationRequest(
      Map<String, dynamic> data) async {
    try {
      final response = await _dio.post('verification-requests', data: data);
      return VerificationRequestModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<VerificationRequestModel> updateVerificationRequest(
      String id, String status,
      {String? remarks}) async {
    try {
      final response = await _dio.patch('verification-requests/$id', data: {
        'status': status,
        if (remarks != null) 'remarks': remarks,
        if (remarks != null)
          'adminNote': remarks, // Compatibility with Org Dash
      });
      return VerificationRequestModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<VerificationRequestModel> updateMessage(
      String id, String message) async {
    try {
      final response = await _dio.patch('verification-requests/$id', data: {
        'message': message,
      });
      return VerificationRequestModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getVerificationProof(String itemId) async {
    try {
      final response = await _dio.get('verification-records/item/$itemId');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }
}
