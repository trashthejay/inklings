import 'package:drift/drift.dart';

enum ProjectCategory {
  idea,
  prayer,
  work,
  writing,
  imagination,
  task,
  thought,
  custom,
}

class ProjectCategoryConverter extends TypeConverter<ProjectCategory, String> {
  const ProjectCategoryConverter();

  @override
  ProjectCategory fromSql(String fromDb) =>
      ProjectCategory.values.byName(fromDb);

  @override
  String toSql(ProjectCategory value) => value.name;
}

class Projects extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get emoji => text()();
  TextColumn get colorHex => text()();
  TextColumn get category =>
      text().map(const ProjectCategoryConverter())();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get description => text().nullable()();
}
