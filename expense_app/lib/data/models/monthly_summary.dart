import 'package:freezed_annotation/freezed_annotation.dart';
import 'expense.dart';

part 'monthly_summary.freezed.dart';

@freezed
class MonthlySummary with _$MonthlySummary {
  const factory MonthlySummary({
    required int yearMonth,
    required double totalSpent,
    required double budgetLimit,
    required Map<String, double> spentByCategory,
    required List<Expense> recentExpenses,
  }) = _MonthlySummary;

  const MonthlySummary._();

  double get budgetRemaining => budgetLimit > 0 ? budgetLimit - totalSpent : 0;
  double get budgetUsedPercent =>
      budgetLimit > 0 ? (totalSpent / budgetLimit).clamp(0.0, 1.0) : 0.0;
  bool get isOverBudget => budgetLimit > 0 && totalSpent > budgetLimit;
}
