
// Experience Provider
import '../data/dummy_data.dart';
import '../models/experience_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
final experienceListProvider = StateNotifierProvider<ExperienceListNotifier, List<ExperienceModel>>((ref) {
  return ExperienceListNotifier();
});

class ExperienceListNotifier extends StateNotifier<List<ExperienceModel>> {
  ExperienceListNotifier() : super(DummyData.experiences);

  void addExperience(ExperienceModel experience) {
    state = [...state, experience];
  }

  // experience_provider.dart - Add to ExperienceNotifier class
  void updateExperience(ExperienceModel updatedExperience) {
    state = [
      for (final exp in state)
        if (exp.id == updatedExperience.id) updatedExperience else exp
    ];
  }

  void deleteExperience(String experienceId) {
    state = state.where((exp) => exp.id != experienceId).toList();
  }
}


