// Project Provider
import '../models/project_model.dart';
import '../services/api_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';
import 'portfolio_provider.dart';

final projectListProvider =
    StateNotifierProvider<ProjectListNotifier, List<ProjectModel>>((ref) {
  final user = ref.watch(authProvider);
  final notifier = ProjectListNotifier(ref);
  if (user != null) {
    notifier.fetchProjects();
  }
  return notifier;
});

class ProjectListNotifier extends StateNotifier<List<ProjectModel>> {
  final ApiService _api = ApiService();
  final Ref ref;

  ProjectListNotifier(this.ref) : super([]);

  Future<void> fetchProjects() async {
    try {
      final list = await _api.getProjects();
      state = list;
    } catch (e) {
      print('Error fetching projects: $e');
    }
  }

  Future<ProjectModel> addProject(ProjectModel project) async {
    try {
      final newProv = await _api.addProject(project.toJson());
      state = [...state, newProv];
      ref.read(portfolioListProvider.notifier).fetchPortfolios();
      return newProv;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProject(ProjectModel updatedProject) async {
    try {
      final newProj =
          await _api.updateProject(updatedProject.id, updatedProject.toJson());
      state = [
        for (final proj in state)
          if (proj.id == newProj.id) newProj else proj
      ];
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteProject(String projectId) async {
    try {
      await _api.deleteProject(projectId);
      state = state.where((proj) => proj.id != projectId).toList();
    } catch (e) {
      rethrow;
    }
  }
}
