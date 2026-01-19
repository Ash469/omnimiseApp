// Experience Provider
import '../models/experience_model.dart';
import '../services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';
import 'portfolio_provider.dart';

final experienceListProvider =
    StateNotifierProvider<ExperienceListNotifier, List<ExperienceModel>>((ref) {
  final user = ref.watch(authProvider);
  final notifier = ExperienceListNotifier(ref);
  if (user != null) {
    notifier.fetchExperiences();
  }
  return notifier;
});

class ExperienceListNotifier extends StateNotifier<List<ExperienceModel>> {
  final ApiService _api = ApiService();
  final Ref ref;

  ExperienceListNotifier(this.ref) : super([]);

  Future<void> fetchExperiences() async {
    try {
      final list = await _api.getExperiences();
      state = list;
    } catch (e) {
      print('Error fetching experiences: $e');
    }
  }

  Future<ExperienceModel> addExperience(ExperienceModel experience) async {
    try {
      final newExp = await _api.addExperience(experience.toJson());
      state = [...state, newExp];
      ref.read(portfolioListProvider.notifier).fetchPortfolios();
      return newExp;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateExperience(ExperienceModel updatedExperience) async {
    try {
      final newExp = await _api.updateExperience(
          updatedExperience.id, updatedExperience.toJson());
      state = [
        for (final exp in state)
          if (exp.id == newExp.id) newExp else exp
      ];
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteExperience(String experienceId) async {
    try {
      await _api.deleteExperience(experienceId);
      state = state.where((exp) => exp.id != experienceId).toList();
    } catch (e) {
      rethrow;
    }
  }
}
