import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/dashboard/domain/services/financial_calculator.dart';
import 'package:christone/shared/widgets/charts/chart_utils.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// One bar per week of expenses, labelled by the Monday that starts the week.
class WeeklySpendingBarChart extends StatelessWidget {
  final List<WeeklySpend> data;
  final double height;
  final String emptyMessage;

  const WeeklySpendingBarChart({
    super.key,
    required this.data,
    this.height = 200,
    this.emptyMessage = 'No spending recorded in the last 8 weeks.',
  });

  static final DateFormat _weekLabel = DateFormat('d MMM');

  @override
  Widget build(BuildContext context) {
    final amounts = data.map((d) => d.amount).toList(growable: false);
    if (data.isEmpty || allZero(amounts)) {
      return ChartPlaceholder(
        height: height,
        icon: Icons.bar_chart_rounded,
        message: emptyMessage,
      );
    }

    final maxY = axisMax(amounts);
    final interval = maxY / 4;
    final labelStyle = ChartStyle.axisLabel(context);
    final barColor = context.colorScheme.primary;
    // Skip every other label when the axis is crowded, always keeping the
    // most recent week's label visible.
    final labelStep = data.length > 6 ? 2 : 1;
    final labelPhase = (data.length - 1) % labelStep;

    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final slot = (constraints.maxWidth - 48) / data.length;
          final barWidth = (slot * 0.5).clamp(6.0, 22.0);
          return BarChart(
            BarChartData(
              minY: 0,
              maxY: maxY,
              alignment: BarChartAlignment.spaceAround,
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: interval,
                getDrawingHorizontalLine: (_) => FlLine(
                  color: ChartStyle.gridLine(context),
                  strokeWidth: 1,
                  dashArray: const [4, 4],
                ),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 48,
                    interval: interval,
                    getTitlesWidget: (value, meta) {
                      if (value > maxY) return const SizedBox.shrink();
                      return SideTitleWidget(
                        meta: meta,
                        space: 4,
                        child: Text(
                          value.asCurrencyCompact,
                          style: labelStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      final index = value.round();
                      if (index < 0 || index >= data.length || index % labelStep != labelPhase) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                        child: Text(_weekLabel.format(data[index].weekStart), style: labelStyle),
                      );
                    },
                  ),
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  getTooltipColor: (_) => ChartStyle.tooltipBackground(context),
                  getTooltipItem: (group, _, rod, __) {
                    final index = group.x.clamp(0, data.length - 1);
                    return BarTooltipItem(
                      'Week of ${_weekLabel.format(data[index].weekStart)}\n${rod.toY.asCurrency}',
                      ChartStyle.tooltip(context),
                    );
                  },
                ),
              ),
              barGroups: [
                for (var i = 0; i < data.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: data[i].amount.isFinite && data[i].amount > 0 ? data[i].amount : 0,
                        width: barWidth,
                        color: barColor,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(barWidth / 3)),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: maxY,
                          color: context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            duration: Duration.zero,
          );
        },
      ),
    );
  }
}
