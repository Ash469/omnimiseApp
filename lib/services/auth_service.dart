import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import '../const/baseUrl.dart';
import 'api_client.dart';

import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final Dio _dio = ApiClient().dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  Future<Map<String, dynamic>> syncFirebaseUser(
      Map<String, dynamic> userData) async {
    try {
      final response = await _dio.post('auth/firebase/sync', data: userData);
      if (response.data != null && response.data['token'] != null) {
        final String token = response.data['token'];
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
    await _storage.deleteAll();
  }

  Future<void> connectProvider(String provider) async {
    try {
      // 1. Try to get the backend token first
      String? token = await _storage.read(key: 'backend_token');

      // 2. Fallback to Firebase ID token if backend token is missing
      if (token == null) {
        final user = _firebaseAuth.currentUser;
        if (user != null) {
          try {
            token = await user.getIdToken();
            print("Using Firebase ID token for integration connection");
          } catch (e) {
            print('Error getting Firebase ID token: $e');
          }
        }
      }

      if (token == null)
        throw 'Authentication token not found. Please log in again.';

      // 3. Construct the URL with source=mobile and auth token
      final url = "${baseUrl}integrations/$provider?token=$token&source=mobile";
      const callbackUrlScheme = "omnimise";

      // 4. Open the browser and wait for redirect
      final result = await FlutterWebAuth2.authenticate(
        url: url,
        callbackUrlScheme: callbackUrlScheme,
      );

      // 5. Parse result (omnimise://connected?status=success&provider=github&username=...)
      final uri = Uri.parse(result);
      final status = uri.queryParameters['status'];

      if (status == 'success') {
        print("Successfully connected to ${uri.queryParameters['provider']}");
      } else {
        print("Connection failed or cancelled");
        throw 'Connection cancelled';
      }
    } catch (e) {
      print("Error connecting provider: $e");
      rethrow;
    }
  }

  Future<Map<String, dynamic>> register(
      String email, String password, String fullName, String username) async {
    try {
      final response = await _dio.post('auth/register', data: {
        'email': email,
        'password': password,
        'name': fullName,
        'username': username,
      });
      return response.data;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    try {
      final response = await _dio.post('auth/verify-otp', data: {
        'email': email,
        'otp': otp,
      });

      if (response.data != null && response.data['token'] != null) {
        final String token = response.data['token'];
        await _storage.write(key: 'backend_token', value: token);
      }
      return response.data;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final response = await _dio.post('auth/forgot-password', data: {
        'email': email,
      });
      return response.data;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> resetPassword(
      String token, String password) async {
    try {
      final response = await _dio.post('auth/reset-password', data: {
        'token': token,
        'password': password,
      });
      return response.data;
    } catch (e) {
      _handleError(e);
      rethrow;
    }
  }

  void _handleError(dynamic e) {
    if (e is DioException) {
      final errorResponse = e.response?.data;
      final errorMessage = errorResponse?['error'] ??
          errorResponse?['message'] ??
          'Server error: ${e.response?.statusCode}';
      final errorDetails = errorResponse?['details'];
      print('Auth Error: $errorMessage');
      if (errorDetails != null) print('Error Details: $errorDetails');
      throw errorMessage;
    }
    throw e;
  }
}
