import '../models/achievement_model.dart';
import '../services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';
import 'portfolio_provider.dart';

final achievementListProvider =
    StateNotifierProvider<AchievementListNotifier, List<AchievementModel>>(
        (ref) {
  final user = ref.watch(authProvider);
  final notifier = AchievementListNotifier(ref);
  if (user != null) {
    notifier.fetchAchievements();
  }
  return notifier;
});

class AchievementListNotifier extends StateNotifier<List<AchievementModel>> {
  final ApiService _api = ApiService();
  final Ref ref;

  AchievementListNotifier(this.ref) : super([]);

  Future<void> fetchAchievements() async {
    try {
      final list = await _api.getAchievements();
      state = list;
    } catch (e) {
      print('Error fetching educations: $e');
    }
  }

  Future<AchievementModel> addAchievement(AchievementModel achievement) async {
    try {
      final newAch = await _api.addAchievement(achievement.toJson());
      state = [...state, newAch];
      ref.read(portfolioListProvider.notifier).fetchPortfolios();
      return newAch;
    } catch (e) {
      print('Error adding education: $e');
      rethrow;
    }
  }

  Future<void> updateAchievement(AchievementModel updatedAchievement) async {
    try {
      final newAch = await _api.updateAchievement(
          updatedAchievement.id, updatedAchievement.toJson());
      state = [
        for (final ach in state)
          if (ach.id == newAch.id) newAch else ach
      ];
    } catch (e) {
      print('Error updating education: $e');
      rethrow;
    }
  }

  Future<void> deleteAchievement(String achievementId) async {
    try {
      await _api.deleteAchievement(achievementId);
      state = state.where((ach) => ach.id != achievementId).toList();
    } catch (e) {
      print('Error deleting education: $e');
      rethrow;
    }
  }
}
