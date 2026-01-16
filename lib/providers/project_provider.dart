
// Project Provider
import '../data/dummy_data.dart';
import '../models/project_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final projectListProvider = StateNotifierProvider<ProjectListNotifier, List<ProjectModel>>((ref) {
  return ProjectListNotifier();
});

class ProjectListNotifier extends StateNotifier<List<ProjectModel>> {
  ProjectListNotifier() : super(DummyData.projects);

  void addProject(ProjectModel project) {
    state = [...state, project];
  }

  // project_provider.dart - Add to ProjectNotifier class
  void updateProject(ProjectModel updatedProject) {
    state = [
      for (final proj in state)
        if (proj.id == updatedProject.id) updatedProject else proj
    ];
  }

  void deleteProject(String projectId) {
    state = state.where((proj) => proj.id != projectId).toList();
  }
}


