import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../database/daos/budget_dao.dart';
import '../models/budget.dart';

const _uuid = Uuid();

class BudgetRepository {
  final BudgetDao _dao;

  BudgetRepository(this._dao);

  Stream<List<Budget>> watchByYearMonth(int yearMonth) =>
      _dao.watchByYearMonth(yearMonth).map((rows) => rows.map(_toModel).toList());

  Future<List<Budget>> getByYearMonth(int yearMonth) async {
    final rows = await _dao.getByYearMonth(yearMonth);
    return rows.map(_toModel).toList();
  }

  Future<double> getOverallLimit(int yearMonth) async {
    final row = await _dao.getOverallBudget(yearMonth);
    return row?.limitAmount ?? 0.0;
  }

  Future<void> save(Budget budget) async {
    await _dao.insertBudget(
      BudgetsTableCompanion.insert(
        id: budget.id,
        categoryId: Value(budget.categoryId),
        yearMonth: budget.yearMonth,
        limitAmount: budget.limitAmount,
      ),
    );
  }

  Future<void> delete(String id) => _dao.deleteBudget(id);

  Budget createNew({
    String? categoryId,
    required int yearMonth,
    required double limitAmount,
  }) {
    return Budget(
      id: _uuid.v4(),
      categoryId: categoryId,
      yearMonth: yearMonth,
      limitAmount: limitAmount,
    );
  }

  static Budget _toModel(BudgetsTableData row) => Budget(
        id: row.id,
        categoryId: row.categoryId,
        yearMonth: row.yearMonth,
        limitAmount: row.limitAmount,
      );
}
