import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/extensions/datetime_extensions.dart';
import '../../core/extensions/double_extensions.dart';
import '../../data/models/expense.dart';
import '../../data/models/category.dart';
import '../../providers/database_provider.dart';
import '../../providers/expense_providers.dart';
import '../../providers/category_providers.dart';
import '../../providers/filter_providers.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/category_chip.dart';

class ExpenseListScreen extends ConsumerWidget {
  const ExpenseListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yearMonth = ref.watch(selectedYearMonthProvider);
    final expensesAsync = ref.watch(expenseListProvider);
    final categoriesAsync = ref.watch(categoryListProvider);
    final filter = ref.watch(filterStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('支出一覧 — ${yearMonth.asLabel}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => ref
                .read(selectedYearMonthProvider.notifier)
                .state = yearMonth.prevMonth,
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => ref
                .read(selectedYearMonthProvider.notifier)
                .state = yearMonth.nextMonth,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/expenses/add'),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          categoriesAsync.when(
            loading: () => const SizedBox(),
            error: (_, __) => const SizedBox(),
            data: (categories) => _FilterBar(
              categories: categories,
              selectedCategoryId: filter.categoryId,
              onCategorySelected: (id) =>
                  ref.read(filterStateProvider.notifier).setCategoryFilter(id),
            ),
          ),
          Expanded(
            child: expensesAsync.when(
              loading: () => const LoadingIndicator(),
              error: (e, _) => Center(child: Text('エラー: $e')),
              data: (expenses) {
                final filtered = filter.categoryId != null
                    ? expenses
                        .where((e) => e.categoryId == filter.categoryId)
                        .toList()
                    : expenses;

                if (filtered.isEmpty) {
                  return EmptyStateWidget(
                    message: '支出がありません',
                    icon: Icons.receipt_long_outlined,
                    actionLabel: '追加する',
                    onAction: () => context.push('/expenses/add'),
                  );
                }

                return categoriesAsync.when(
                  loading: () => const LoadingIndicator(),
                  error: (_, __) => const SizedBox(),
                  data: (categories) {
                    final catMap = {for (final c in categories) c.id: c};
                    return _GroupedExpenseList(
                      expenses: filtered,
                      categoryMap: catMap,
                      onEdit: (e) => context.push('/expenses/${e.id}'),
                      onDelete: (e) async {
                        final ok = await showConfirmDialog(
                          context,
                          title: '支出を削除',
                          content: 'この支出を削除しますか？',
                        );
                        if (ok) {
                          await ref
                              .read(expenseRepositoryProvider)
                              .delete(e.id);
                        }
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final List<Category> categories;
  final String? selectedCategoryId;
  final void Function(String?) onCategorySelected;

  const _FilterBar({
    required this.categories,
    required this.selectedCategoryId,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: const Text('すべて'),
              selected: selectedCategoryId == null,
              onSelected: (_) => onCategorySelected(null),
            ),
          ),
          ...categories.map((cat) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: CategoryChip(
                  category: cat,
                  selected: selectedCategoryId == cat.id,
                  onTap: () => onCategorySelected(
                    selectedCategoryId == cat.id ? null : cat.id,
                  ),
                ),
              )),
        ],
      ),
    );
  }
}

class _GroupedExpenseList extends StatelessWidget {
  final List<Expense> expenses;
  final Map<String, Category> categoryMap;
  final void Function(Expense) onEdit;
  final void Function(Expense) onDelete;

  const _GroupedExpenseList({
    required this.expenses,
    required this.categoryMap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<Expense>>{};
    for (final e in expenses) {
      final key = e.date.toDateLabel();
      grouped.putIfAbsent(key, () => []).add(e);
    }

    final keys = grouped.keys.toList();
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: keys.length,
      itemBuilder: (ctx, i) {
        final key = keys[i];
        final dayExpenses = grouped[key]!;
        final dayTotal = dayExpenses.fold(0.0, (s, e) => s + e.amount);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(key,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          )),
                  Text(
                    dayTotal.toCurrencyString(),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  ),
                ],
              ),
            ),
            ...dayExpenses.map((expense) {
              final cat = categoryMap[expense.categoryId];
              return Dismissible(
                key: ValueKey(expense.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.error,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (_) async {
                  return await showConfirmDialog(
                    context,
                    title: '支出を削除',
                    content: 'この支出を削除しますか？',
                  );
                },
                onDismissed: (_) => onDelete(expense),
                child: Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    onTap: () => onEdit(expense),
                    leading: CircleAvatar(
                      backgroundColor:
                          Color(cat?.colorValue ?? 0xFF78909C).withOpacity(0.15),
                      child: Icon(
                        IconData(
                          cat?.iconCodePoint ?? Icons.more_horiz.codePoint,
                          fontFamily: 'MaterialIcons',
                        ),
                        color: Color(cat?.colorValue ?? 0xFF78909C),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      expense.note?.isNotEmpty == true
                          ? expense.note!
                          : (cat?.name ?? '不明'),
                    ),
                    subtitle: cat != null ? Text(cat.name) : null,
                    trailing: Text(
                      expense.amount.toCurrencyString(),
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
