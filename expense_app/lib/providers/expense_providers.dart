import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/expense.dart';
import '../data/models/monthly_summary.dart';
import 'database_provider.dart';
import 'filter_providers.dart';

final selectedYearMonthProvider = StateProvider<int>((ref) {
  final now = DateTime.now();
  return now.year * 100 + now.month;
});

final expenseListProvider = StreamProvider.autoDispose<List<Expense>>((ref) {
  final repo = ref.watch(expenseRepositoryProvider);
  final yearMonth = ref.watch(selectedYearMonthProvider);
  final filter = ref.watch(filterStateProvider);
  return repo.watchByYearMonth(yearMonth, categoryId: filter.categoryId);
});

final monthlySummaryProvider =
    FutureProvider.autoDispose<MonthlySummary>((ref) async {
  final expenseRepo = ref.watch(expenseRepositoryProvider);
  final budgetRepo = ref.watch(budgetRepositoryProvider);
  final yearMonth = ref.watch(selectedYearMonthProvider);

  final expenses = await expenseRepo.getByYearMonth(yearMonth);
  final spentByCategory = await expenseRepo.sumByCategoryForMonth(yearMonth);
  final budgetLimit = await budgetRepo.getOverallLimit(yearMonth);

  return MonthlySummary(
    yearMonth: yearMonth,
    totalSpent: expenses.fold(0.0, (sum, e) => sum + e.amount),
    budgetLimit: budgetLimit,
    spentByCategory: spentByCategory,
    recentExpenses: expenses.take(5).toList(),
  );
});

final yearlyTrendProvider =
    FutureProvider.autoDispose<List<MapEntry<int, double>>>((ref) async {
  final repo = ref.watch(expenseRepositoryProvider);
  final now = DateTime.now();
  final yearMonths = List.generate(6, (i) {
    var m = now.month - i;
    var y = now.year;
    while (m <= 0) {
      m += 12;
      y--;
    }
    return y * 100 + m;
  }).reversed.toList();

  final totals = await repo.monthlyTotals(yearMonths);
  return List.generate(yearMonths.length, (i) => MapEntry(yearMonths[i], totals[i]));
});

final categorySpendingProvider =
    FutureProvider.autoDispose<Map<String, double>>((ref) async {
  final repo = ref.watch(expenseRepositoryProvider);
  final yearMonth = ref.watch(selectedYearMonthProvider);
  return repo.sumByCategoryForMonth(yearMonth);
});
