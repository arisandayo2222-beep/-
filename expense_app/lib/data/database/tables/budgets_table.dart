import 'package:drift/drift.dart';

class BudgetsTable extends Table {
  TextColumn get id => text()();
  TextColumn get categoryId => text().nullable()();
  IntColumn get yearMonth => integer()();
  RealColumn get limitAmount => real()();

  @override
  Set<Column> get primaryKey => {id};
}
