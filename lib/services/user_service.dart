import 'package:dio/dio.dart';
import '../models/user_model.dart';
import 'api_client.dart';

class UserService {
  final Dio _dio = ApiClient().dio;

  Future<UserModel> getMe() async {
    try {
      final response = await _dio.get('users/me');
      print('getMe Response: ${response.data}'); // DEBUG LOG
      return UserModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProfile({
    String? location,
    List<String>? languages,
  }) async {
    try {
      final Map<String, dynamic> updateData = {};

      if (location != null) {
        updateData['location'] = location;
      }

      if (languages != null) {
        updateData['languages'] = languages;
      }

      // ✅ FIXED: Use _dio directly (already initialized)
      final response = await _dio.patch(
        'users/me',  // ✅ Correct endpoint (no /api/v1)
        data: updateData,
      );

      if (response.statusCode == 200) {
        print('✅ Profile updated successfully');
      }
    } catch (e) {
      print('Error updating profile: $e');
      rethrow;
    }
  }

  Future<UserModel?> getUserById(String idOrUsername) async {
    try {
      final response = await _dio.get('users/$idOrUsername');
      return UserModel.fromJson(response.data);
    } catch (e) {
      return null;
    }
  }

  Future<UserModel> updateMe(Map<String, dynamic> data) async {
    try {
      final response = await _dio.patch('users/me', data: data);
      return UserModel.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> globalSearch(String query) async {
    try {
      if (query.length < 2) return [];
      final response = await _dio.get('search', queryParameters: {'q': query});
      if (response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
      return [];
    } catch (e) {
      print('Global Search Error: $e');
      return [];
    }
  }

  Future<List<UserModel>> searchUsers(String query) async {
    try {
      final response =
          await _dio.get('users/search', queryParameters: {'q': query});
      final List<dynamic> list =
          response.data is List ? response.data : response.data['users'] ?? [];
      return list.map((e) => UserModel.fromJson(e)).toList();
    } catch (e) {
      print('Search Users Error: $e');
      return [];
    }
  }

  Future<List<UserModel>> getFollowers(String userId) async {
    try {
      final response = await _dio.get('/users/$userId/followers');
      print('Followers Response: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;
        final list = data is List ? data : (data['followers'] ?? []);

        return (list as List).map((json) {
          // Extract the nested followerId object
          if (json is Map) {
            final userData =
                Map<String, dynamic>.from(json['followerId'] ?? json);
            if (json.containsKey('onModel')) {
              userData['onModel'] = json['onModel'];
            }
            return UserModel.fromJson(userData);
          }
          return UserModel.fromJson(json as Map<String, dynamic>);
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching followers: $e');
      return [];
    }
  }

  Future<List<UserModel>> getFollowing(String userId) async {
    try {
      final response = await _dio.get('/users/$userId/following');
      print('Following Response: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;
        final list = data is List ? data : (data['following'] ?? []);

        return (list as List).map((json) {
          // Extract the nested followingId object
          if (json is Map) {
            final userData =
                Map<String, dynamic>.from(json['followingId'] ?? json);
            if (json.containsKey('onModel')) {
              userData['onModel'] = json['onModel'];
            }
            return UserModel.fromJson(userData);
          }
          return UserModel.fromJson(json as Map<String, dynamic>);
        }).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching following: $e');
      return [];
    }
  }

  Future<void> updateFCMToken(String token, String deviceType) async {
    try {
      await _dio.put('user/fcm-token', data: {
        'token': token,
        'deviceType': deviceType,
      });
    } catch (e) {
      print('Update FCM Token Error: $e');
      rethrow;
    }
  }

  Future<void> deleteFCMToken(String token) async {
    try {
      await _dio.delete('user/fcm-token', data: {'token': token});
    } catch (e) {
      print('Delete FCM Token Error: $e');
      rethrow;
    }
  }

  Future<String> uploadAvatar(dynamic file) async {
    try {
      String fileName = file.path.split('/').last;
      FormData formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path, filename: fileName),
      });

      final response = await _dio.post('upload', data: formData);
      return response.data['url'];
    } catch (e) {
      print('Upload Avatar Error: $e');
      rethrow;
    }
  }
}
