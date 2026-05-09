import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/categories_table.dart';

part 'category_dao.g.dart';

@DriftAccessor(tables: [CategoriesTable])
class CategoryDao extends DatabaseAccessor<AppDatabase>
    with _$CategoryDaoMixin {
  CategoryDao(super.db);

  Stream<List<CategoriesTableData>> watchAll() =>
      (select(categoriesTable)
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .watch();

  Future<List<CategoriesTableData>> getAll() =>
      (select(categoriesTable)
            ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
          .get();

  Future<CategoriesTableData?> getById(String id) =>
      (select(categoriesTable)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> insertCategory(CategoriesTableCompanion category) =>
      into(categoriesTable).insert(category);

  Future<void> updateCategory(CategoriesTableCompanion category) =>
      (update(categoriesTable)..where((t) => t.id.equals(category.id.value)))
          .write(category);

  Future<void> deleteCategory(String id) =>
      (delete(categoriesTable)..where((t) => t.id.equals(id))).go();

  Future<int> count() async {
    final result = await (selectOnly(categoriesTable)
          ..addColumns([categoriesTable.id.count()]))
        .getSingle();
    return result.read(categoriesTable.id.count()) ?? 0;
  }
}
