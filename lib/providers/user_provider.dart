import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../services/follow_service.dart';
import '../services/user_service.dart';

final viewModeProvider = StateProvider<bool>((ref) => true);

final userByIdProvider =
    FutureProvider.family<UserModel?, String>((ref, userId) async {
  return UserService().getUserById(userId);
});

final userFollowStatusProvider =
    FutureProvider.family<Map<String, dynamic>, String>((ref, userId) async {
  return FollowService().getFollowStatus(userId, 'User');
});
