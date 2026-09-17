import 'dart:math' as math;

import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/dashboard/domain/services/financial_calculator.dart';
import 'package:christone/shared/widgets/charts/chart_utils.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Daily spending as an area line, one point per day, labelled by weekday.
class SpendingTrendChart extends StatelessWidget {
  final List<DailySpend> data;
  final double height;
  final String emptyMessage;

  const SpendingTrendChart({
    super.key,
    required this.data,
    this.height = 200,
    this.emptyMessage = 'No spending recorded in the last 7 days.',
  });

  static final DateFormat _dayLabel = DateFormat('EEE');
  static final DateFormat _tooltipDate = DateFormat('EEE, d MMM');

  @override
  Widget build(BuildContext context) {
    final amounts = data.map((d) => d.amount).toList(growable: false);
    if (data.isEmpty || allZero(amounts)) {
      return ChartPlaceholder(
        height: height,
        icon: Icons.show_chart_rounded,
        message: emptyMessage,
      );
    }

    final maxY = axisMax(amounts);
    final interval = maxY / 4;
    final single = data.length == 1;
    final lineColor = context.colorScheme.primary;
    final labelStyle = ChartStyle.axisLabel(context);

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          minX: single ? -0.5 : 0,
          maxX: single ? 0.5 : (data.length - 1).toDouble(),
          minY: 0,
          maxY: maxY,
          clipData: const FlClipData.none(),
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
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final index = value.round();
                  if ((value - index).abs() > 0.01 || index < 0 || index >= data.length) {
                    return const SizedBox.shrink();
                  }
                  return SideTitleWidget(
                    meta: meta,
                    fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                    child: Text(_dayLabel.format(data[index].day), style: labelStyle),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              fitInsideHorizontally: true,
              fitInsideVertically: true,
              getTooltipColor: (_) => ChartStyle.tooltipBackground(context),
              getTooltipItems: (spots) => spots.map((spot) {
                final index = spot.x.round().clamp(0, data.length - 1);
                return LineTooltipItem(
                  '${_tooltipDate.format(data[index].day)}\n${spot.y.asCurrency}',
                  ChartStyle.tooltip(context),
                );
              }).toList(growable: false),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (var i = 0; i < data.length; i++)
                  FlSpot(i.toDouble(), math.max(0, data[i].amount)),
              ],
              isCurved: data.length > 2,
              preventCurveOverShooting: true,
              color: lineColor,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: data.length <= 14,
                getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                  radius: 3.5,
                  color: context.colorScheme.surface,
                  strokeWidth: 2,
                  strokeColor: lineColor,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    lineColor.withValues(alpha: 0.28),
                    lineColor.withValues(alpha: 0.02),
                  ],
                ),
              ),
            ),
          ],
        ),
        duration: Duration.zero,
      ),
    );
  }
}
