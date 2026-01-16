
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

  // education_provider.dart - Add to EducationNotifier class
  void updateEducation(EducationModel updatedEducation) {
    state = [
      for (final edu in state)
        if (edu.id == updatedEducation.id) updatedEducation else edu
    ];
  }

  void deleteEducation(String educationId) {
    state = state.where((edu) => edu.id != educationId).toList();
  }
}

