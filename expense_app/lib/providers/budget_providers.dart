import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/budget.dart';
import 'database_provider.dart';
import 'expense_providers.dart';

final budgetListProvider = StreamProvider.autoDispose<List<Budget>>((ref) {
  final yearMonth = ref.watch(selectedYearMonthProvider);
  return ref.watch(budgetRepositoryProvider).watchByYearMonth(yearMonth);
});
