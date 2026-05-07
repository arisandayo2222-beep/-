import 'package:freezed_annotation/freezed_annotation.dart';

part 'expense.freezed.dart';

@freezed
class Expense with _$Expense {
  const factory Expense({
    required String id,
    required double amount,
    required String categoryId,
    required DateTime date,
    String? note,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _Expense;
}
