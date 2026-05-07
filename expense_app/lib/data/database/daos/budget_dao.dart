import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/budgets_table.dart';

part 'budget_dao.g.dart';

@DriftAccessor(tables: [BudgetsTable])
class BudgetDao extends DatabaseAccessor<AppDatabase> with _$BudgetDaoMixin {
  BudgetDao(super.db);

  Stream<List<BudgetsTableData>> watchByYearMonth(int yearMonth) =>
      (select(budgetsTable)
            ..where((t) => t.yearMonth.equals(yearMonth)))
          .watch();

  Future<List<BudgetsTableData>> getByYearMonth(int yearMonth) =>
      (select(budgetsTable)..where((t) => t.yearMonth.equals(yearMonth))).get();

  Future<BudgetsTableData?> getOverallBudget(int yearMonth) =>
      (select(budgetsTable)
            ..where((t) =>
                t.yearMonth.equals(yearMonth) &
                t.categoryId.isNull()))
          .getSingleOrNull();

  Future<void> insertBudget(BudgetsTableCompanion budget) =>
      into(budgetsTable).insert(budget, mode: InsertMode.insertOrReplace);

  Future<void> deleteBudget(String id) =>
      (delete(budgetsTable)..where((t) => t.id.equals(id))).go();
}
