import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../capture/capture_providers.dart';

export '../capture/capture_providers.dart' show noteDaoProvider;

final projectDaoProvider = Provider<ProjectDao>(
  (ref) => AppDatabase.instance.projectDao,
);

/// Whenever the projects stream emits, re-fetch counts via the join query.
/// asyncMap ensures only one outstanding Future at a time.
final projectsWithCountProvider =
    StreamProvider<List<ProjectWithNoteCount>>((ref) {
  final dao = ref.watch(projectDaoProvider);
  return dao.getAllProjects().asyncMap((_) => dao.getProjectsWithNoteCount());
});

final projectByIdProvider =
    StreamProvider.family<Project?, int>((ref, id) {
  final dao = ref.watch(projectDaoProvider);
  return dao.getAllProjects().map(
        (list) => list.where((p) => p.id == id).firstOrNull,
      );
});

final notesByProjectProvider =
    StreamProvider.family<List<Note>, int>((ref, projectId) {
  final dao = ref.watch(noteDaoProvider);
  return dao.getNotesByProject(projectId);
});
