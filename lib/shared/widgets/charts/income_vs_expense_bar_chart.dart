import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/dashboard/domain/services/financial_calculator.dart';
import 'package:christone/shared/widgets/charts/chart_utils.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Grouped bars of income beside expense for each month.
class IncomeVsExpenseBarChart extends StatelessWidget {
  final List<MonthlyTotals> data;
  final double height;
  final String emptyMessage;

  const IncomeVsExpenseBarChart({
    super.key,
    required this.data,
    this.height = 220,
    this.emptyMessage = 'No income or expenses recorded in the last 6 months.',
  });

  static final DateFormat _monthLabel = DateFormat('MMM');
  static final DateFormat _tooltipMonth = DateFormat('MMM yyyy');

  @override
  Widget build(BuildContext context) {
    final values = [
      for (final m in data) ...[m.income, m.expense],
    ];
    if (data.isEmpty || allZero(values)) {
      return ChartPlaceholder(
        height: height,
        icon: Icons.stacked_bar_chart_rounded,
        message: emptyMessage,
      );
    }

    final maxY = axisMax(values);
    final interval = maxY / 4;
    final labelStyle = ChartStyle.axisLabel(context);
    final incomeColor = context.appColors.income;
    final expenseColor = context.appColors.expense;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.end,
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.xs,
          children: [
            ChartLegendItem(color: incomeColor, label: 'Income'),
            ChartLegendItem(color: expenseColor, label: 'Expense'),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: height,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final slot = (constraints.maxWidth - 48) / data.length;
              final barWidth = (slot * 0.28).clamp(4.0, 16.0);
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
                          if (index < 0 || index >= data.length) return const SizedBox.shrink();
                          return SideTitleWidget(
                            meta: meta,
                            fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                            child: Text(_monthLabel.format(data[index].month), style: labelStyle),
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
                      getTooltipItem: (group, _, rod, rodIndex) {
                        final index = group.x.clamp(0, data.length - 1);
                        final kind = rodIndex == 0 ? 'Income' : 'Expense';
                        return BarTooltipItem(
                          '${_tooltipMonth.format(data[index].month)}\n$kind ${rod.toY.asCurrency}',
                          ChartStyle.tooltip(context),
                        );
                      },
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < data.length; i++)
                      BarChartGroupData(
                        x: i,
                        barsSpace: 3,
                        barRods: [
                          _rod(data[i].income, barWidth, incomeColor),
                          _rod(data[i].expense, barWidth, expenseColor),
                        ],
                      ),
                  ],
                ),
                duration: Duration.zero,
              );
            },
          ),
        ),
      ],
    );
  }

  static BarChartRodData _rod(double value, double width, Color color) {
    return BarChartRodData(
      toY: value.isFinite && value > 0 ? value : 0,
      width: width,
      color: color,
      borderRadius: BorderRadius.vertical(top: Radius.circular(width / 3)),
    );
  }
}
