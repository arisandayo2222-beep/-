import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/expenses_table.dart';
import '../tables/categories_table.dart';

part 'expense_dao.g.dart';

@DriftAccessor(tables: [ExpensesTable, CategoriesTable])
class ExpenseDao extends DatabaseAccessor<AppDatabase> with _$ExpenseDaoMixin {
  ExpenseDao(super.db);

  Stream<List<ExpensesTableData>> watchByYearMonth(
    int yearMonth, {
    String? categoryId,
  }) {
    final y = yearMonth ~/ 100;
    final m = yearMonth % 100;
    final start = DateTime(y, m, 1);
    final end = DateTime(y, m + 1, 0, 23, 59, 59);

    var query = select(expensesTable)
      ..where((t) => t.date.isBetweenValues(start, end))
      ..orderBy([(t) => OrderingTerm.desc(t.date)]);

    if (categoryId != null) {
      query = query..where((t) => t.categoryId.equals(categoryId));
    }

    return query.watch();
  }

  Future<List<ExpensesTableData>> getByYearMonth(int yearMonth) {
    final y = yearMonth ~/ 100;
    final m = yearMonth % 100;
    final start = DateTime(y, m, 1);
    final end = DateTime(y, m + 1, 0, 23, 59, 59);
    return (select(expensesTable)
          ..where((t) => t.date.isBetweenValues(start, end))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .get();
  }

  Future<Map<String, double>> sumByCategoryForMonth(int yearMonth) async {
    final rows = await getByYearMonth(yearMonth);
    final result = <String, double>{};
    for (final row in rows) {
      result[row.categoryId] = (result[row.categoryId] ?? 0) + row.amount;
    }
    return result;
  }

  Future<List<double>> monthlyTotals(List<int> yearMonths) async {
    final totals = <double>[];
    for (final ym in yearMonths) {
      final rows = await getByYearMonth(ym);
      totals.add(rows.fold(0.0, (sum, r) => sum + r.amount));
    }
    return totals;
  }

  Future<void> insertExpense(ExpensesTableCompanion expense) =>
      into(expensesTable).insert(expense);

  Future<void> updateExpense(ExpensesTableCompanion expense) =>
      (update(expensesTable)..where((t) => t.id.equals(expense.id.value)))
          .write(expense);

  Future<void> deleteExpense(String id) =>
      (delete(expensesTable)..where((t) => t.id.equals(id))).go();

  Future<ExpensesTableData?> getById(String id) =>
      (select(expensesTable)..where((t) => t.id.equals(id))).getSingleOrNull();
}
