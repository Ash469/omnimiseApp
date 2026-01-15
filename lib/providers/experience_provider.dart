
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

  void updateExperience(ExperienceModel experience) {
    state = [
      for (final e in state)
        if (e.id == experience.id) experience else e,
    ];
  }

  void deleteExperience(String id) {
    state = state.where((e) => e.id != id).toList();
  }
}


//
//
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../models/experience_model.dart';
// import '../data/dummy_data.dart';
//
// final experienceListProvider =
// NotifierProvider<ExperienceListNotifier, List<ExperienceModel>>(
//   ExperienceListNotifier.new,
// );
//
// class ExperienceListNotifier extends Notifier<List<ExperienceModel>> {
//   @override
//   List<ExperienceModel> build() {
//     return DummyData.experiences;
//   }
//
//   void addExperience(ExperienceModel experience) {
//     state = [...state, experience];
//   }
//
//   void updateExperience(ExperienceModel experience) {
//     state = [
//       for (final e in state)
//         if (e.id == experience.id) experience else e,
//     ];
//   }
//
//   void deleteExperience(String id) {
//     state = state.where((e) => e.id != id).toList();
//   }
// }
