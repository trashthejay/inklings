import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/notes_table.dart';
import 'tables/projects_table.dart';
import 'tables/connections_table.dart';
import 'tables/ai_interactions_table.dart';

part 'app_database.g.dart';
part 'daos/note_dao.dart';
part 'daos/project_dao.dart';
part 'daos/connection_dao.dart';

@DriftDatabase(
  tables: [Notes, Projects, Connections, AiInteractions],
  daos: [NoteDao, ProjectDao, ConnectionDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase._() : super(_openConnection());

  static final AppDatabase instance = AppDatabase._();

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'inklings_db');
  }
}
