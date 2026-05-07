import 'package:freezed_annotation/freezed_annotation.dart';

part 'category.freezed.dart';

@freezed
class Category with _$Category {
  const factory Category({
    required String id,
    required String name,
    required int colorValue,
    required int iconCodePoint,
    required bool isDefault,
    required int sortOrder,
  }) = _Category;
}
