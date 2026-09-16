import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class SpendingLineChart extends StatelessWidget {
  final List<FlSpot> spots;
  final Color? lineColor;
  final List<Color>? gradientColors;
  final bool showGrid;
  final bool showDots;
  final double? minY;
  final double? maxY;
  final List<String>? bottomTitles;
  final double height;

  const SpendingLineChart({
    super.key,
    required this.spots,
    this.lineColor,
    this.gradientColors,
    this.showGrid = true,
    this.showDots = true,
    this.minY,
    this.maxY,
    this.bottomTitles,
    this.height = 200,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final finalLineColor = lineColor ?? theme.colorScheme.primary;
    final finalGradientColors = gradientColors ?? 
      [finalLineColor.withValues(alpha: 0.3), finalLineColor.withValues(alpha: 0.0)];

    return SizedBox(
      height: height,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: showGrid,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              strokeWidth: 1,
              dashArray: [5, 5],
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: bottomTitles != null,
                reservedSize: 30,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  if (bottomTitles == null) return const SizedBox.shrink();
                  final index = value.toInt();
                  if (index >= 0 && index < bottomTitles!.length) {
                    return SideTitleWidget(
                      meta: meta,
                      child: Text(
                        bottomTitles![index],
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (value, meta) {
                  return Text(
                    value.compact(),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: spots.isNotEmpty ? spots.length.toDouble() - 1 : 0,
          minY: minY,
          maxY: maxY,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: finalLineColor,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: showDots),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: finalGradientColors,
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (touchedSpot) => theme.colorScheme.inverseSurface,
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((touchedSpot) {
                  return LineTooltipItem(
                    touchedSpot.y.toString(),
                    theme.textTheme.labelMedium!.copyWith(color: theme.colorScheme.onInverseSurface),
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }
}

extension on double {
  String compact() {
    if (this >= 1000) {
      return '${(this / 1000).toStringAsFixed(1)}k';
    }
    return toStringAsFixed(0);
  }
}
