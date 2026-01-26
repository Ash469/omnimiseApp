import 'package:dio/dio.dart';
import '../models/post_model.dart';
import 'api_client.dart';

class PostService {
  final Dio _dio = ApiClient().dio;

  Future<PostModel> createPost({
    required String content,
    List<String>? media,
    List<String>? tags,
    String? orgId,
  }) async {
    try {
      final response = await _dio.post(
        'posts',
        data: {
          'content': content,
          if (media != null && media.isNotEmpty) 'media': media,
          if (tags != null && tags.isNotEmpty) 'tags': tags,
          if (orgId != null) 'orgId': orgId,
        },
      );
      return PostModel.fromJson(response.data);
    } catch (e) {
      // print('Error creating post: $e');
      rethrow;
    }
  }

  Future<List<PostModel>> getGlobalFeed() async {
    try {
      final response = await _dio.get('/posts');
      if (response.statusCode == 200) {
        final data = response.data as List;
        return data
            .map((json) => PostModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      // print('Error fetching global feed: $e');
      return [];
    }
  }

  Future<List<PostModel>> getUserPosts(String username) async {
    try {
      final response = await _dio.get('/users/$username/posts');
      if (response.statusCode == 200) {
        final data = response.data as List;
        return data
            .map((json) => PostModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      // print('Error fetching user posts: $e');
      return [];
    }
  }

  Future<List<PostModel>> getOrgPosts(String slug) async {
    try {
      final response = await _dio.get('/public/organizations/$slug/posts');
      if (response.statusCode == 200) {
        final data = response.data as List;
        return data
            .map((json) => PostModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      // print('Error fetching organization posts: $e');
      return [];
    }
  }

  Future<List<PostModel>> getPortfolioPosts(
      String identifier, String? roleId) async {
    try {
      final url = roleId != null
          ? '/users/$identifier/posts?role=$roleId'
          : '/users/$identifier/posts';
      final response = await _dio.get(url);
      if (response.statusCode == 200) {
        final data = response.data as List;
        return data
            .map((json) => PostModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      // print('Error fetching portfolio posts: $e');
      return [];
    }
  }

  Future<void> likePost(String postId) async {
    try {
      await _dio.post('/posts/$postId/like');
    } catch (e) {
      // print('Error liking post: $e');
      rethrow;
    }
  }
}
