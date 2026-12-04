import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../state/dashboard_controller.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  int _touched = -1;

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DashboardController>();
    final theme = Theme.of(context);
    if (c.loading) return const Center(child: CircularProgressIndicator());

    final cats = c.spendingByCategory;
    final total = cats.fold<double>(0, (s, e) => s + e.amount);
    final daily = c.dailySpend;
    final maxY = (daily.fold<double>(0, (a, b) => a > b ? a : b) * 1.2)
        .clamp(10, double.infinity)
        .toDouble();
    final muted = theme.colorScheme.onSurfaceVariant;
    final budget = c.range == InsightRange.week ? 600.0 : 2400.0;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text('Insights',
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          SegmentedButton<InsightRange>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: InsightRange.week, label: Text('This week')),
              ButtonSegment(value: InsightRange.month, label: Text('30 days')),
            ],
            selected: {c.range},
            onSelectionChanged: (s) {
              setState(() => _touched = -1);
              c.setRange(s.first);
            },
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                  child: _MiniStat(
                      label: 'Income',
                      value: c.incomeInRange,
                      color: AppColors.accent,
                      icon: Icons.south_west_rounded)),
              const SizedBox(width: 12),
              Expanded(
                  child: _MiniStat(
                      label: 'Spent',
                      value: c.spentInRange,
                      color: AppColors.danger,
                      icon: Icons.north_east_rounded)),
            ],
          ),
          const SizedBox(height: 16),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Daily spending',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                SizedBox(
                  height: 170,
                  child: LineChart(
                    LineChartData(
                      minY: 0,
                      maxY: maxY,
                      gridData: FlGridData(
                        drawVerticalLine: false,
                        horizontalInterval: maxY / 4,
                        getDrawingHorizontalLine: (_) => FlLine(
                            color: muted.withValues(alpha: 0.12),
                            strokeWidth: 1),
                      ),
                      clipData: const FlClipData.all(),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 44,
                            interval: maxY / 4,
                            getTitlesWidget: (v, meta) => SideTitleWidget(
                              meta: meta,
                              child: Text('\$${v.round()}',
                                  style: TextStyle(color: muted, fontSize: 10)),
                            ),
                          ),
                        ),
                      ),
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipColor: (_) =>
                              theme.colorScheme.inverseSurface,
                          getTooltipItems: (spots) => [
                            for (final s in spots)
                              LineTooltipItem(
                                  Fmt.money(s.y),
                                  TextStyle(
                                      color: theme.colorScheme.onInverseSurface,
                                      fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: [
                            for (var i = 0; i < daily.length; i++)
                              FlSpot(i.toDouble(), daily[i])
                          ],
                          isCurved: true,
                          preventCurveOverShooting: true,
                          curveSmoothness: 0.2,
                          color: AppColors.primary,
                          barWidth: 3,
                          dotData: FlDotData(show: daily.length <= 7),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.primary.withValues(alpha: 0.3),
                                AppColors.primary.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    duration: const Duration(milliseconds: 500),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('By category',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 200,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 62,
                          pieTouchData: PieTouchData(
                            touchCallback: (event, resp) {
                              if (!event.isInterestedForInteractions ||
                                  resp?.touchedSection == null) {
                                if (_touched != -1) {
                                  setState(() => _touched = -1);
                                }
                                return;
                              }
                              setState(() => _touched =
                                  resp!.touchedSection!.touchedSectionIndex);
                            },
                          ),
                          sections: [
                            for (var i = 0; i < cats.length; i++)
                              PieChartSectionData(
                                value: cats[i].amount,
                                color: AppColors.categoryPalette[
                                    i % AppColors.categoryPalette.length],
                                radius: _touched == i ? 34 : 26,
                                showTitle: false,
                              ),
                          ],
                        ),
                        duration: const Duration(milliseconds: 400),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _touched >= 0 && _touched < cats.length
                                ? cats[_touched].category.label
                                : 'Total spent',
                            style: TextStyle(color: muted, fontSize: 12),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            Fmt.money(_touched >= 0 && _touched < cats.length
                                ? cats[_touched].amount
                                : total),
                            style: theme.textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < cats.length; i++)
                  _CategoryRow(
                    spend: cats[i],
                    share: total == 0 ? 0 : cats[i].amount / total,
                    color: AppColors
                        .categoryPalette[i % AppColors.categoryPalette.length],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _BudgetCard(spent: c.spentInRange, budget: budget),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
        ),
        child: child,
      );
}

class _MiniStat extends StatelessWidget {
  const _MiniStat(
      {required this.label,
      required this.value,
      required this.color,
      required this.icon});
  final String label;
  final double value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _Card(
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.14),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 12)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(Fmt.money(value),
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow(
      {required this.spend, required this.share, required this.color});
  final CategorySpend spend;
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(spend.category.icon, color: color, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(spend.category.label,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600)),
                    ),
                    Text(Fmt.money(spend.amount),
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: share,
                    minHeight: 6,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.spent, required this.budget});
  final double spent;
  final double budget;

  @override
  Widget build(BuildContext context) {
    final ratio = (spent / budget).clamp(0, 1).toDouble();
    final over = spent > budget;
    final left = budget - spent;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: over
              ? [AppColors.danger, const Color(0xFFFF8A65)]
              : [const Color(0xFF0EA5A4), AppColors.accent],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: ratio,
                  strokeWidth: 7,
                  color: Colors.white,
                  backgroundColor: Colors.white24,
                  strokeCap: StrokeCap.round,
                ),
                Center(
                  child: Text('${(ratio * 100).round()}%',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(over ? 'Over budget' : 'On track 🎯',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16)),
                const SizedBox(height: 4),
                Text(
                  over
                      ? '${Fmt.money(-left)} over your ${Fmt.money(budget)} budget'
                      : '${Fmt.money(left)} left of your ${Fmt.money(budget)} budget',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
