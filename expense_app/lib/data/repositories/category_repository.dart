import 'package:drift/drift.dart' show Value;
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../database/daos/category_dao.dart';
import '../models/category.dart';

const _uuid = Uuid();

class CategoryRepository {
  final CategoryDao _dao;

  CategoryRepository(this._dao);

  Stream<List<Category>> watchAll() =>
      _dao.watchAll().map((rows) => rows.map(_toModel).toList());

  Future<List<Category>> getAll() async {
    final rows = await _dao.getAll();
    return rows.map(_toModel).toList();
  }

  Future<Category?> getById(String id) async {
    final row = await _dao.getById(id);
    return row == null ? null : _toModel(row);
  }

  Future<void> save(Category category) async {
    final companion = CategoriesTableCompanion.insert(
      id: category.id,
      name: category.name,
      colorValue: category.colorValue,
      iconCodePoint: category.iconCodePoint,
      isDefault: Value(category.isDefault),
      sortOrder: Value(category.sortOrder),
    );
    final existing = await _dao.getById(category.id);
    if (existing == null) {
      await _dao.insertCategory(companion);
    } else {
      await _dao.updateCategory(companion);
    }
  }

  Future<void> delete(String id) => _dao.deleteCategory(id);

  Category createNew({
    required String name,
    required int colorValue,
    required int iconCodePoint,
  }) {
    return Category(
      id: _uuid.v4(),
      name: name,
      colorValue: colorValue,
      iconCodePoint: iconCodePoint,
      isDefault: false,
      sortOrder: 999,
    );
  }

  static Category _toModel(CategoriesTableData row) => Category(
        id: row.id,
        name: row.name,
        colorValue: row.colorValue,
        iconCodePoint: row.iconCodePoint,
        isDefault: row.isDefault,
        sortOrder: row.sortOrder,
      );
}
