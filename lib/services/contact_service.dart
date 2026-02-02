import 'package:dio/dio.dart';
import '../models/contact_request_model.dart';
import 'api_client.dart';

class ContactService {
  final Dio _dio = ApiClient().dio;

  Future<ContactRequestModel> createContactRequest(String targetUserId) async {
    try {
      final response = await _dio.post('contact-requests', data: {
        'targetUserId': targetUserId,
      });
      return ContactRequestModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<ContactRequestModel>> getIncomingRequests() async {
    try {
      final response = await _dio
          .get('contact-requests', queryParameters: {'type': 'incoming'});
      final List<dynamic> list = response.data is List
          ? response.data
          : response.data['requests'] ?? [];
      return list.map((e) => ContactRequestModel.fromJson(e)).toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<ContactRequestModel> submitResponse(
      String requestId, Map<String, String> details) async {
    try {
      final response = await _dio.patch('contact-requests/$requestId/respond',
          data: details);
      return ContactRequestModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<ContactRequestModel> getRequestById(String id) async {
    try {
      final response = await _dio.get('contact-requests/$id');
      return ContactRequestModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }
}
