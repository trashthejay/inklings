import 'package:drift/drift.dart';

import 'projects_table.dart';

class Notes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  TextColumn get audioPath => text().nullable()();
  IntColumn get projectId =>
      integer().nullable().references(Projects, #id)();
  RealColumn get aiConfidence => real().nullable()();
  BoolColumn get aiSuggestionPending =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isStarred =>
      boolean().withDefault(const Constant(false))();
}
