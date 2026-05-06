part of '../app_database.dart';

@DriftAccessor(tables: [Notes, Projects])
class NoteDao extends DatabaseAccessor<AppDatabase> with _$NoteDaoMixin {
  NoteDao(super.db);

  Stream<List<Note>> getAllNotes() =>
      (select(notes)..orderBy([(n) => OrderingTerm.desc(n.createdAt)])).watch();

  Future<Note?> getNoteById(int id) =>
      (select(notes)..where((n) => n.id.equals(id))).getSingleOrNull();

  Future<int> insertNote(NotesCompanion note) => into(notes).insert(note);

  Future<bool> updateNote(Note note) => update(notes).replace(note);

  Future<int> deleteNote(int id) =>
      (delete(notes)..where((n) => n.id.equals(id))).go();

  Stream<List<Note>> getUnclassifiedNotes() =>
      (select(notes)..where((n) => n.projectId.isNull())).watch();

  Stream<List<Note>> getNotesByProject(int projectId) =>
      (select(notes)
            ..where((n) => n.projectId.equals(projectId))
            ..orderBy([(n) => OrderingTerm.desc(n.createdAt)]))
          .watch();
}
