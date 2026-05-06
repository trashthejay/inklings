part of '../app_database.dart';

@DriftAccessor(tables: [Connections])
class ConnectionDao extends DatabaseAccessor<AppDatabase>
    with _$ConnectionDaoMixin {
  ConnectionDao(super.db);

  Stream<List<Connection>> getConnectionsForNote(int noteId) =>
      (select(connections)
            ..where(
              (c) => c.noteIdA.equals(noteId) | c.noteIdB.equals(noteId),
            ))
          .watch();

  Future<int> insertConnection(ConnectionsCompanion connection) =>
      into(connections).insert(connection);

  Future<List<Connection>> getConnectionsByStrength({
    double minStrength = 0.0,
  }) =>
      (select(connections)
            ..where((c) => c.strength.isBiggerOrEqualValue(minStrength))
            ..orderBy([(c) => OrderingTerm.desc(c.strength)]))
          .get();
}
