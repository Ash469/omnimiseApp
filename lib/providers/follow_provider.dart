import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/follow_service.dart';

class FollowState {
  final bool isFollowing;
  final bool isLoading;
  final String? error;

  FollowState({
    required this.isFollowing,
    this.isLoading = false,
    this.error,
  });

  FollowState copyWith({
    bool? isFollowing,
    bool? isLoading,
    String? error,
  }) {
    return FollowState(
      isFollowing: isFollowing ?? this.isFollowing,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class FollowNotifier extends StateNotifier<FollowState> {
  final FollowService _followService = FollowService();
  final String targetId;
  final String targetType;

  FollowNotifier({
    required this.targetId,
    required this.targetType,
  }) : super(FollowState(isFollowing: false)) {
    _initializeFollowStatus();
  }

  Future<void> _initializeFollowStatus() async {
    try {
      final status = await _followService.getFollowStatus(
        targetId,
        targetType,
      );
      state = state.copyWith(isFollowing: status['isFollowing'] ?? false);
    } catch (e) {
      print('Error initializing follow status: $e');
    }
  }

  Future<void> toggleFollow() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _followService.toggleFollow(targetId, targetType);
      state = state.copyWith(isFollowing: !state.isFollowing, isLoading: false);
      print('✅ [FollowNotifier] Follow toggled: ${state.isFollowing}');
    } catch (e) {
      print('❌ [FollowNotifier] Error toggling follow: $e');
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      rethrow;
    }
  }
}

// Provider factory for individual follow states
final followProvider = StateNotifierProvider.family<
    FollowNotifier,
    FollowState,
    ({String targetId, String targetType})>((ref, params) {
  return FollowNotifier(
    targetId: params.targetId,
    targetType: params.targetType,
  );
});
