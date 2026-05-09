import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../database/daos/expense_dao.dart';
import '../models/expense.dart';

const _uuid = Uuid();

class ExpenseRepository {
  final ExpenseDao _dao;

  ExpenseRepository(this._dao);

  Stream<List<Expense>> watchByYearMonth(int yearMonth, {String? categoryId}) {
    return _dao
        .watchByYearMonth(yearMonth, categoryId: categoryId)
        .map((rows) => rows.map(_toModel).toList());
  }

  Future<List<Expense>> getByYearMonth(int yearMonth) async {
    final rows = await _dao.getByYearMonth(yearMonth);
    return rows.map(_toModel).toList();
  }

  Future<Map<String, double>> sumByCategoryForMonth(int yearMonth) =>
      _dao.sumByCategoryForMonth(yearMonth);

  Future<List<double>> monthlyTotals(List<int> yearMonths) =>
      _dao.monthlyTotals(yearMonths);

  Future<Expense?> getById(String id) async {
    final row = await _dao.getById(id);
    return row == null ? null : _toModel(row);
  }

  Future<void> save(Expense expense) async {
    final companion = ExpensesTableCompanion.insert(
      id: expense.id,
      amount: expense.amount,
      categoryId: expense.categoryId,
      date: expense.date,
      note: Value(expense.note),
      createdAt: expense.createdAt,
      updatedAt: Value(expense.updatedAt),
    );
    final existing = await _dao.getById(expense.id);
    if (existing == null) {
      await _dao.insertExpense(companion);
    } else {
      await _dao.updateExpense(companion);
    }
  }

  Future<void> delete(String id) => _dao.deleteExpense(id);

  Expense create({
    required double amount,
    required String categoryId,
    required DateTime date,
    String? note,
  }) {
    return Expense(
      id: _uuid.v4(),
      amount: amount,
      categoryId: categoryId,
      date: date,
      note: note,
      createdAt: DateTime.now(),
    );
  }

  static Expense _toModel(ExpensesTableData row) => Expense(
        id: row.id,
        amount: row.amount,
        categoryId: row.categoryId,
        date: row.date,
        note: row.note,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );
}
