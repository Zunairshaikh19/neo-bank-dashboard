import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../state/dashboard_controller.dart';

/// Compact 7-day spending bar chart for the home dashboard.
class SpendingSnapshot extends StatelessWidget {
  const SpendingSnapshot({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    // Always show the last 7 days here, regardless of the Insights range.
    final today = DateTime.now();
    final days = List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));
    final values = List<double>.filled(7, 0);
    for (final t in c.transactions.where((t) => t.category.isSpending)) {
      final diff = DateTime(today.year, today.month, today.day)
          .difference(DateTime(t.date.year, t.date.month, t.date.day))
          .inDays;
      if (diff >= 0 && diff < 7) values[6 - diff] += t.amount.abs();
    }
    final total = values.fold<double>(0, (a, b) => a + b);
    final maxY = (values.reduce((a, b) => a > b ? a : b) * 1.25)
        .clamp(10, double.infinity)
        .toDouble();

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Spending this week',
                        style:
                            theme.textTheme.bodyMedium?.copyWith(color: muted)),
                    const SizedBox(height: 4),
                    Text(Fmt.money(total),
                        style: theme.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.trending_down_rounded,
                        color: AppColors.accent, size: 16),
                    SizedBox(width: 4),
                    Text('12% vs last wk',
                        style: TextStyle(
                            color: AppColors.accent,
                            fontWeight: FontWeight.w700,
                            fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 130,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => theme.colorScheme.inverseSurface,
                    getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                      Fmt.money(rod.toY),
                      TextStyle(
                          color: theme.colorScheme.onInverseSurface,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      getTitlesWidget: (v, meta) => SideTitleWidget(
                        meta: meta,
                        child: Text(
                            DateFormat('E')
                                .format(days[v.toInt()])
                                .substring(0, 2),
                            style: TextStyle(color: muted, fontSize: 11)),
                      ),
                    ),
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < 7; i++)
                    BarChartGroupData(x: i, barRods: [
                      BarChartRodData(
                        toY: values[i],
                        width: 18,
                        borderRadius: BorderRadius.circular(6),
                        color: i == 6
                            ? AppColors.primary
                            : AppColors.primary.withValues(alpha: 0.35),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: maxY,
                          color: muted.withValues(alpha: 0.08),
                        ),
                      ),
                    ]),
                ],
              ),
              duration: const Duration(milliseconds: 600),
            ),
          ),
        ],
      ),
    );
  }
}
