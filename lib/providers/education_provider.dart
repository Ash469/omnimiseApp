import '../models/education_model.dart';
import '../services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';
import 'portfolio_provider.dart';

final educationListProvider =
    StateNotifierProvider<EducationListNotifier, List<EducationModel>>((ref) {
  // Reset or re-fetch when auth changes
  final user = ref.watch(authProvider);
  final notifier = EducationListNotifier(ref);
  if (user != null) {
    notifier.fetchEducations();
  }
  return notifier;
});

class EducationListNotifier extends StateNotifier<List<EducationModel>> {
  final ApiService _api = ApiService();
  final Ref ref;

  EducationListNotifier(this.ref) : super([]);

  Future<void> fetchEducations() async {
    try {
      final list = await _api.getEducations();
      state = list;
    } catch (e) {
      // Handle error (maybe log or set empty)
      print('Error fetching educations: $e');
    }
  }

  Future<EducationModel> addEducation(EducationModel education) async {
    try {
      // Backend generates ID, so we send the data (excluding ID if new, but model has ID required)
      // We pass the fields.
      final newEdu = await _api.addEducation(education.toJson());
      state = [...state, newEdu];
      ref.read(portfolioListProvider.notifier).fetchPortfolios();
      return newEdu;
    } catch (e) {
      print('Error adding education: $e');
      rethrow;
    }
  }

  Future<void> updateEducation(EducationModel updatedEducation) async {
    try {
      final newEdu = await _api.updateEducation(
          updatedEducation.id, updatedEducation.toJson());
      state = [
        for (final edu in state)
          if (edu.id == newEdu.id) newEdu else edu
      ];
    } catch (e) {
      print('Error updating education: $e');
      rethrow;
    }
  }

  Future<void> deleteEducation(String educationId) async {
    try {
      await _api.deleteEducation(educationId);
      state = state.where((edu) => edu.id != educationId).toList();
    } catch (e) {
      print('Error deleting education: $e');
      rethrow;
    }
  }
}
