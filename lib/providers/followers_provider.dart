import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';

final userServiceProvider = Provider((ref) => UserService());

final followersListProvider = FutureProvider.family<List<UserModel>, String>(
  (ref, userId) async {
    final service = ref.watch(userServiceProvider);
    try {
      return await service.getFollowers(userId);
    } catch (e) {
      print('Error fetching followers: $e');
      return [];
    }
  },
);

final followingListProvider = FutureProvider.family<List<UserModel>, String>(
  (ref, userId) async {
    final service = ref.watch(userServiceProvider);
    try {
      return await service.getFollowing(userId);
    } catch (e) {
      print('Error fetching following: $e');
      return [];
    }
  },
);
