import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../core/constants/default_categories.dart';
import 'tables/expenses_table.dart';
import 'tables/categories_table.dart';
import 'tables/budgets_table.dart';
import 'daos/expense_dao.dart';
import 'daos/category_dao.dart';
import 'daos/budget_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [ExpensesTable, CategoriesTable, BudgetsTable],
  daos: [ExpenseDao, CategoryDao, BudgetDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaultCategories();
        },
      );

  Future<void> _seedDefaultCategories() async {
    for (var i = 0; i < defaultCategories.length; i++) {
      final cat = defaultCategories[i];
      await into(categoriesTable).insert(
        CategoriesTableCompanion.insert(
          id: cat.id,
          name: cat.name,
          colorValue: cat.colorValue,
          iconCodePoint: cat.icon.codePoint,
          isDefault: Value(true),
          sortOrder: Value(i),
        ),
      );
    }
  }
}

QueryExecutor _openConnection() {
  return driftDatabase(name: 'expense_app_db');
}
