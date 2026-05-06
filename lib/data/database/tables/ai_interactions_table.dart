import 'package:drift/drift.dart';

import 'notes_table.dart';

enum AiInteractionType {
  classification,
  connection,
  clarification,
  development,
}

class AiInteractionTypeConverter
    extends TypeConverter<AiInteractionType, String> {
  const AiInteractionTypeConverter();

  @override
  AiInteractionType fromSql(String fromDb) =>
      AiInteractionType.values.byName(fromDb);

  @override
  String toSql(AiInteractionType value) => value.name;
}

class AiInteractions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get noteId => integer().references(Notes, #id)();
  TextColumn get prompt => text()();
  TextColumn get response => text()();
  TextColumn get type =>
      text().map(const AiInteractionTypeConverter())();
  DateTimeColumn get createdAt => dateTime()();
}
