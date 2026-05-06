import 'package:drift/drift.dart';

import 'notes_table.dart';

class Connections extends Table {
  IntColumn get id => integer().autoIncrement()();
  @ReferenceName('connectionsAsNoteA')
  IntColumn get noteIdA => integer().references(Notes, #id)();
  @ReferenceName('connectionsAsNoteB')
  IntColumn get noteIdB => integer().references(Notes, #id)();
  RealColumn get strength => real()();
  TextColumn get reason => text()();
  DateTimeColumn get createdAt => dateTime()();
}
