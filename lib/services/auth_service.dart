import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_client.dart';

class AuthService {
  final Dio _dio = ApiClient().dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<Map<String, dynamic>> syncFirebaseUser(
      Map<String, dynamic> userData) async {
    try {
      final response = await _dio.post('auth/firebase/sync', data: userData);

      // Check for backend token and save it
      if (response.data != null && response.data['token'] != null) {
        final String token = response.data['token'];
        print('Backend Token Received: $token'); // Debug
        await _storage.write(key: 'backend_token', value: token);
      }

      return response.data;
    } catch (e) {
      if (e is DioException) {
        final errorResponse = e.response?.data;
        final errorMessage = errorResponse?['error'] ??
            errorResponse?['message'] ??
            'Server error: ${e.response?.statusCode}';
        final errorDetails = errorResponse?['details'];
        print('Firebase Sync Error: $errorMessage');
        if (errorDetails != null) print('Error Details: $errorDetails');
        throw errorMessage;
      }
      rethrow;
    }
  }

  Future<void> logout() async {
    // No need to delete tokens, Firebase handles this
    // Just clear any local storage if needed
    await _storage.deleteAll();
  }
}
