
// Education Provider
import '../data/dummy_data.dart';
import '../models/education_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final educationListProvider = StateNotifierProvider<EducationListNotifier, List<EducationModel>>((ref) {
  return EducationListNotifier();
});

class EducationListNotifier extends StateNotifier<List<EducationModel>> {
  EducationListNotifier() : super(DummyData.educations);

  void addEducation(EducationModel education) {
    state = [...state, education];
  }

  void updateEducation(EducationModel education) {
    state = [
      for (final e in state)
        if (e.id == education.id) education else e,
    ];
  }

  void deleteEducation(String id) {
    state = state.where((e) => e.id != id).toList();
  }
}

//
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../models/education_model.dart';
// import '../data/dummy_data.dart';
//
// final educationListProvider =
// NotifierProvider<EducationListNotifier, List<EducationModel>>(
//   EducationListNotifier.new,
// );
//
// class EducationListNotifier extends Notifier<List<EducationModel>> {
//   @override
//   List<EducationModel> build() {
//     return DummyData.educations;
//   }
//
//   void addEducation(EducationModel education) {
//     state = [...state, education];
//   }
//
//   void updateEducation(EducationModel education) {
//     state = [
//       for (final e in state)
//         if (e.id == education.id) education else e,
//     ];
//   }
//
//   void deleteEducation(String id) {
//     state = state.where((e) => e.id != id).toList();
//   }
// }
//
