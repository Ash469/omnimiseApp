import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/post_model.dart';
import '../services/post_service.dart';

final postServiceProvider = Provider((ref) => PostService());

final userPostsProvider = FutureProvider.family<List<PostModel>, String>(
  (ref, username) async {
    final service = ref.watch(postServiceProvider);
    try {
      return await service.getUserPosts(username);
    } catch (e) {
      print('Error fetching user posts: $e');
      return [];
    }
  },
);

final orgPostsProvider = FutureProvider.family<List<PostModel>, String>(
  (ref, slug) async {
    final service = ref.watch(postServiceProvider);
    try {
      return await service.getOrgPosts(slug);
    } catch (e) {
      print('Error fetching organization posts: $e');
      return [];
    }
  },
);

final portfolioPostsProvider = FutureProvider.family<List<PostModel>,
    ({String identifier, String? roleId})>(
  (ref, params) async {
    final service = ref.watch(postServiceProvider);
    try {
      return await service.getPortfolioPosts(params.identifier, params.roleId);
    } catch (e) {
      print('Error fetching portfolio posts: $e');
      return [];
    }
  },
);
