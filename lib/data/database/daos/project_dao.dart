part of '../app_database.dart';

class ProjectWithNoteCount {
  final Project project;
  final int noteCount;

  const ProjectWithNoteCount({
    required this.project,
    required this.noteCount,
  });
}

@DriftAccessor(tables: [Projects, Notes])
class ProjectDao extends DatabaseAccessor<AppDatabase>
    with _$ProjectDaoMixin {
  ProjectDao(super.db);

  Stream<List<Project>> getAllProjects() =>
      (select(projects)..orderBy([(p) => OrderingTerm.asc(p.name)])).watch();

  Future<Project?> getProjectById(int id) =>
      (select(projects)..where((p) => p.id.equals(id))).getSingleOrNull();

  Future<int> insertProject(ProjectsCompanion project) =>
      into(projects).insert(project);

  Future<bool> updateProject(Project project) =>
      update(projects).replace(project);

  Future<int> deleteProject(int id) =>
      (delete(projects)..where((p) => p.id.equals(id))).go();

  Future<List<ProjectWithNoteCount>> getProjectsWithNoteCount() async {
    final noteCount = notes.id.count();
    final query = select(projects).join([
      leftOuterJoin(notes, notes.projectId.equalsExp(projects.id)),
    ]);
    query.addColumns([noteCount]);
    query.groupBy([projects.id]);

    final rows = await query.get();
    return rows
        .map((row) => ProjectWithNoteCount(
              project: row.readTable(projects),
              noteCount: row.read(noteCount) ?? 0,
            ))
        .toList();
  }
}
