import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/double_extensions.dart';
import '../../data/models/category.dart';
import '../../providers/expense_providers.dart';
import '../../providers/category_providers.dart';
import '../../widgets/loading_indicator.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trendAsync = ref.watch(yearlyTrendProvider);
    final categorySpendingAsync = ref.watch(categorySpendingProvider);
    final categoriesAsync = ref.watch(categoryListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('分析')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('支出トレンド（6ヶ月）',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          trendAsync.when(
            loading: () => const SizedBox(height: 200, child: LoadingIndicator()),
            error: (e, _) => Text('エラー: $e'),
            data: (trend) => _MonthlyBarChart(trend: trend),
          ),
          const SizedBox(height: 24),
          Text('カテゴリ別内訳',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          categorySpendingAsync.when(
            loading: () => const SizedBox(height: 200, child: LoadingIndicator()),
            error: (e, _) => Text('エラー: $e'),
            data: (spending) => categoriesAsync.when(
              loading: () => const SizedBox(height: 200, child: LoadingIndicator()),
              error: (e, _) => Text('エラー: $e'),
              data: (categories) {
                final catMap = {for (final c in categories) c.id: c};
                return _CategoryPieChart(
                  spending: spending,
                  categoryMap: catMap,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthlyBarChart extends StatelessWidget {
  final List<MapEntry<int, double>> trend;

  const _MonthlyBarChart({required this.trend});

  @override
  Widget build(BuildContext context) {
    if (trend.isEmpty) return const SizedBox(height: 200);

    final maxY = trend.map((e) => e.value).reduce((a, b) => a > b ? a : b);
    final effectiveMax = maxY <= 0 ? 10000.0 : maxY * 1.2;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              maxY: effectiveMax,
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    return BarTooltipItem(
                      rod.toY.toCurrencyString(),
                      const TextStyle(color: Colors.white, fontSize: 12),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= trend.length) {
                        return const SizedBox();
                      }
                      final ym = trend[idx].key;
                      return Text(
                        '${ym % 100}月',
                        style: const TextStyle(fontSize: 11),
                      );
                    },
                  ),
                ),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barGroups: trend.asMap().entries.map((entry) {
                return BarChartGroupData(
                  x: entry.key,
                  barRods: [
                    BarChartRodData(
                      toY: entry.value.value,
                      color: const Color(0xFF38BDF8),
                      width: 20,
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(6)),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryPieChart extends StatefulWidget {
  final Map<String, double> spending;
  final Map<String, Category> categoryMap;

  const _CategoryPieChart({
    required this.spending,
    required this.categoryMap,
  });

  @override
  State<_CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<_CategoryPieChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    if (widget.spending.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Center(child: Text('データがありません')),
        ),
      );
    }

    final entries = widget.spending.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold(0.0, (s, e) => s + e.value);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              height: 220,
              child: PieChart(
                PieChartData(
                  pieTouchData: PieTouchData(
                    touchCallback: (event, response) {
                      setState(() {
                        if (response?.touchedSection != null) {
                          _touchedIndex = response!
                              .touchedSection!.touchedSectionIndex;
                        } else {
                          _touchedIndex = -1;
                        }
                      });
                    },
                  ),
                  sections: entries.asMap().entries.map((entry) {
                    final i = entry.key;
                    final e = entry.value;
                    final cat = widget.categoryMap[e.key];
                    final color = Color(cat?.colorValue ?? 0xFF78909C);
                    final isTouched = i == _touchedIndex;
                    final pct = total > 0 ? (e.value / total * 100) : 0;

                    return PieChartSectionData(
                      value: e.value,
                      color: color,
                      radius: isTouched ? 90 : 75,
                      title: '${pct.toStringAsFixed(1)}%',
                      titleStyle: const TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  }).toList(),
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
            const SizedBox(height: 16),
            ...entries.take(5).map((e) {
              final cat = widget.categoryMap[e.key];
              final color = Color(cat?.colorValue ?? 0xFF78909C);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(cat?.name ?? '不明',
                        style: Theme.of(context).textTheme.bodyMedium),
                    const Spacer(),
                    Text(e.value.toCurrencyString(),
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
