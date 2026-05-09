import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/datetime_extensions.dart';
import '../../core/extensions/double_extensions.dart';
import '../../providers/expense_providers.dart';
import '../../providers/budget_providers.dart';
import '../../providers/category_providers.dart';
import '../../providers/database_provider.dart';
import '../../widgets/loading_indicator.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yearMonth = ref.watch(selectedYearMonthProvider);
    final summaryAsync = ref.watch(monthlySummaryProvider);
    ref.watch(budgetListProvider);
    final categoriesAsync = ref.watch(categoryListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('予算管理 — ${yearMonth.asLabel}'),
      ),
      body: summaryAsync.when(
        loading: () => const LoadingIndicator(),
        error: (e, _) => Center(child: Text('エラー: $e')),
        data: (summary) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('月間予算',
                            style: Theme.of(context).textTheme.titleMedium),
                        TextButton.icon(
                          icon: const Icon(Icons.edit, size: 16),
                          label: const Text('設定'),
                          onPressed: () => _showBudgetDialog(
                            context,
                            ref,
                            yearMonth: yearMonth,
                            current: summary.budgetLimit,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      summary.budgetLimit > 0
                          ? summary.budgetLimit.toCurrencyString()
                          : '未設定',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    if (summary.budgetLimit > 0) ...[
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: summary.budgetUsedPercent,
                        minHeight: 8,
                        color: summary.isOverBudget
                            ? Theme.of(context).colorScheme.error
                            : const Color(0xFF38BDF8),
                        backgroundColor:
                            Theme.of(context).colorScheme.surfaceContainerHighest,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('支出: ${summary.totalSpent.toCurrencyString()}'),
                          Text(
                            summary.isOverBudget
                                ? '超過: ${(summary.totalSpent - summary.budgetLimit).toCurrencyString()}'
                                : '残り: ${summary.budgetRemaining.toCurrencyString()}',
                            style: TextStyle(
                              color: summary.isOverBudget
                                  ? Theme.of(context).colorScheme.error
                                  : Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('カテゴリ別支出',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            categoriesAsync.when(
              loading: () => const LoadingIndicator(),
              error: (e, _) => Text('エラー: $e'),
              data: (categories) {
                if (summary.spentByCategory.isEmpty) {
                  return const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('この月の支出はまだありません')),
                    ),
                  );
                }
                final catMap = {for (final c in categories) c.id: c};
                final sortedEntries = summary.spentByCategory.entries
                    .where((e) => e.value > 0)
                    .toList()
                  ..sort((a, b) => b.value.compareTo(a.value));
                return Column(
                  children: sortedEntries.map<Widget>((entry) {
                    final cat = catMap[entry.key];
                    final color = Color(cat?.colorValue ?? 0xFF78909C);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: color.withOpacity(0.15),
                          child: Icon(
                            IconData(
                              cat?.iconCodePoint ??
                                  Icons.more_horiz.codePoint,
                              fontFamily: 'MaterialIcons',
                            ),
                            color: color,
                            size: 20,
                          ),
                        ),
                        title: Text(cat?.name ?? '不明'),
                        trailing: Text(
                          entry.value.toCurrencyString(),
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showBudgetDialog(
    BuildContext context,
    WidgetRef ref, {
    required int yearMonth,
    required double current,
  }) {
    final controller = TextEditingController(
      text: current > 0 ? current.toStringAsFixed(0) : '',
    );
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('月間予算を設定'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: false),
          decoration: const InputDecoration(
            labelText: '予算額',
            prefixText: '¥ ',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('キャンセル'),
          ),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(
                  controller.text.replaceAll(',', ''));
              if (amount != null && amount > 0) {
                final repo = ref.read(budgetRepositoryProvider);
                final existing = await repo.getByYearMonth(yearMonth);
                final overallBudget = existing
                    .where((b) => b.categoryId == null)
                    .firstOrNull;
                if (overallBudget != null) {
                  await repo.save(overallBudget.copyWith(
                      limitAmount: amount));
                } else {
                  await repo.save(repo.createNew(
                    yearMonth: yearMonth,
                    limitAmount: amount,
                  ));
                }
                ref.invalidate(monthlySummaryProvider);
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('設定'),
          ),
        ],
      ),
    );
  }
}
