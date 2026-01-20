import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../const/baseUrl.dart';

class ApiClient {
  late Dio dio;
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Singleton pattern
  static final ApiClient _instance = ApiClient._internal();

  factory ApiClient() {
    return _instance;
  }

  ApiClient._internal() {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add interceptor for Firebase ID token
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        // 1. Try to get Backend Custom Token first (unless it's a sync request)
        final isSyncRequest = options.path.contains('auth/firebase/sync');
        String? token;

        if (!isSyncRequest) {
          token = await _storage.read(key: 'backend_token');
        }

        // 2. If no backend token or if it's a sync request, use Firebase ID token
        if (token == null) {
          final user = _auth.currentUser;
          if (user != null) {
            try {
              token =
                  await user.getIdToken(isSyncRequest); // Force refresh if sync
            } catch (e) {
              print('Error getting Firebase ID token: $e');
            }
          }
        }

        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }

        return handler.next(options);
      },
      onError: (DioException e, handler) async {
        if (e.response != null) {
          print(
              'API Error: ${e.response?.statusCode} ${e.requestOptions.method} ${e.requestOptions.path}');
          print('Error Body: ${e.response?.data}');
        }

        if (e.response?.statusCode == 401) {
          // Check if we have already retried
          if (e.requestOptions.extra['retried'] == true) {
            await _auth.signOut();
            return handler.next(e);
          }

          try {
            // Force refresh token
            final user = _auth.currentUser;
            if (user != null) {
              final newToken = await user.getIdToken(true);
              if (newToken != null) {
                // Update headers with new token
                e.requestOptions.headers['Authorization'] = 'Bearer $newToken';
                // Mark request as retried
                e.requestOptions.extra['retried'] = true;
                // Retry request
                final response = await dio.fetch(e.requestOptions);
                return handler.resolve(response);
              }
            }
          } catch (tokenError) {
            print('Token refresh failed: $tokenError');
          }
        }
        return handler.next(e);
      },
    ));
  }
}
