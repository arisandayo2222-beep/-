import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/extensions/datetime_extensions.dart';
import '../../core/extensions/double_extensions.dart';
import '../../providers/expense_providers.dart';
import '../../providers/category_providers.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/empty_state_widget.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yearMonth = ref.watch(selectedYearMonthProvider);
    final summaryAsync = ref.watch(monthlySummaryProvider);
    final categoriesAsync = ref.watch(categoryListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('支出管理'),
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => ref
                .read(selectedYearMonthProvider.notifier)
                .state = yearMonth.prevMonth,
          ),
          TextButton(
            onPressed: () => ref.read(selectedYearMonthProvider.notifier).state =
                DateTime.now().yearMonth,
            child: Text(yearMonth.asLabel,
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () => ref
                .read(selectedYearMonthProvider.notifier)
                .state = yearMonth.nextMonth,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/expenses/add'),
        icon: const Icon(Icons.add),
        label: const Text('支出を追加'),
      ),
      body: summaryAsync.when(
        loading: () => const LoadingIndicator(),
        error: (e, _) => Center(child: Text('エラー: $e')),
        data: (summary) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _SummaryCard(
              totalSpent: summary.totalSpent,
              budgetLimit: summary.budgetLimit,
              budgetUsedPercent: summary.budgetUsedPercent,
              isOverBudget: summary.isOverBudget,
            ),
            const SizedBox(height: 16),
            if (summary.recentExpenses.isEmpty)
              EmptyStateWidget(
                message: 'この月の支出はまだありません',
                icon: Icons.receipt_long_outlined,
                actionLabel: '最初の支出を追加',
                onAction: () => context.push('/expenses/add'),
              )
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('最近の支出',
                      style: Theme.of(context).textTheme.titleMedium),
                  TextButton(
                    onPressed: () => context.go('/expenses'),
                    child: const Text('すべて表示'),
                  ),
                ],
              ),
              categoriesAsync.when(
                loading: () => const LoadingIndicator(),
                error: (e, _) => const SizedBox(),
                data: (categories) {
                  final catMap = {for (final c in categories) c.id: c};
                  return Column(
                    children: summary.recentExpenses.map((expense) {
                      final cat = catMap[expense.categoryId];
                      return _ExpenseTile(
                        amount: expense.amount,
                        categoryName: cat?.name ?? '不明',
                        categoryColor: Color(cat?.colorValue ?? 0xFF78909C),
                        categoryIcon: IconData(
                          cat?.iconCodePoint ?? Icons.more_horiz.codePoint,
                          fontFamily: 'MaterialIcons',
                        ),
                        date: expense.date,
                        note: expense.note,
                        onTap: () => context.push('/expenses/${expense.id}'),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final double totalSpent;
  final double budgetLimit;
  final double budgetUsedPercent;
  final bool isOverBudget;

  const _SummaryCard({
    required this.totalSpent,
    required this.budgetLimit,
    required this.budgetUsedPercent,
    required this.isOverBudget,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progressColor = isOverBudget
        ? theme.colorScheme.error
        : const Color(0xFF38BDF8);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('今月の支出合計', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(
              totalSpent.toCurrencyString(),
              style: theme.textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            if (budgetLimit > 0) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('予算: ${budgetLimit.toCurrencyString()}',
                      style: theme.textTheme.bodySmall),
                  Text(
                    isOverBudget
                        ? '予算超過'
                        : '残り: ${(budgetLimit - totalSpent).toCurrencyString()}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color:
                          isOverBudget ? theme.colorScheme.error : theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: budgetUsedPercent,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  color: progressColor,
                  minHeight: 8,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ExpenseTile extends StatelessWidget {
  final double amount;
  final String categoryName;
  final Color categoryColor;
  final IconData categoryIcon;
  final DateTime date;
  final String? note;
  final VoidCallback? onTap;

  const _ExpenseTile({
    required this.amount,
    required this.categoryName,
    required this.categoryColor,
    required this.categoryIcon,
    required this.date,
    this.note,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: categoryColor.withOpacity(0.15),
          child: Icon(categoryIcon, color: categoryColor, size: 20),
        ),
        title: Text(note?.isNotEmpty == true ? note! : categoryName),
        subtitle: Text(
            '${categoryName} • ${date.toShortDateLabel()}'),
        trailing: Text(
          amount.toCurrencyString(),
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
