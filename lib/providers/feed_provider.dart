import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/post_model.dart';
import '../services/post_service.dart';

final postServiceProvider = Provider((ref) => PostService());

final globalFeedProvider = FutureProvider<List<PostModel>>((ref) async {
  final service = ref.watch(postServiceProvider);
  try {
    return await service.getGlobalFeed();
  } catch (e) {
    print('Error fetching global feed: $e');
    return [];
  }
});

final userPostsProvider = FutureProvider.family<List<PostModel>, String>(
  (ref, userId) async {
    final service = ref.watch(postServiceProvider);
    try {
      return await service.getUserPosts(userId);
    } catch (e) {
      print('Error fetching user posts: $e');
      return [];
    }
  },
);

final orgPostsProvider = FutureProvider.family<List<PostModel>, String>(
  (ref, orgId) async {
    final service = ref.watch(postServiceProvider);
    try {
      return await service.getOrgPosts(orgId);
    } catch (e) {
      print('Error fetching organization posts: $e');
      return [];
    }
  },
);

final portfolioPostsProvider = FutureProvider.family<List<PostModel>, ({String userId, String? roleId})>(
  (ref, params) async {
    final service = ref.watch(postServiceProvider);
    try {
      return await service.getPortfolioPosts(params.userId, params.roleId);
    } catch (e) {
      print('Error fetching portfolio posts: $e');
      return [];
    }
  },
);
