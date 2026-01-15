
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

  void updateProject(ProjectModel project) {
    state = [
      for (final p in state)
        if (p.id == project.id) project else p,
    ];
  }

  void deleteProject(String id) {
    state = state.where((p) => p.id != id).toList();
  }
}


//
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../data/dummy_data.dart';
// import '../models/project_model.dart';
//
// final projectListProvider =
// NotifierProvider<ProjectListNotifier, List<ProjectModel>>(
//   ProjectListNotifier.new,
// );
//
// class ProjectListNotifier extends Notifier<List<ProjectModel>> {
//   @override
//   List<ProjectModel> build() {
//     return DummyData.projects;
//   }
//
//   void addProject(ProjectModel project) {
//     state = [...state, project];
//   }
//
//   void updateProject(ProjectModel project) {
//     state = [
//       for (final p in state)
//         if (p.id == project.id) project else p,
//     ];
//   }
//
//   void deleteProject(String id) {
//     state = state.where((p) => p.id != id).toList();
//   }
// }
//
