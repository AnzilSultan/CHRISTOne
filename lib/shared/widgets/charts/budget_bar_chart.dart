import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class BarGroup {
  final String label;
  final double planned;
  final double actual;

  const BarGroup({
    required this.label,
    required this.planned,
    required this.actual,
  });
}

class BudgetBarChart extends StatelessWidget {
  final List<BarGroup> groups;
  final double height;
  final Color? plannedColor;
  final Color? actualColor;

  const BudgetBarChart({
    super.key,
    required this.groups,
    this.height = 200,
    this.plannedColor,
    this.actualColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final finalPlannedColor = plannedColor ?? theme.colorScheme.primaryContainer;
    final finalActualColor = actualColor ?? theme.colorScheme.primary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: height,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: _getMaxY(),
              barTouchData: BarTouchData(
                enabled: true,
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => theme.colorScheme.inverseSurface,
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    return BarTooltipItem(
                      rod.toY.toStringAsFixed(0),
                      theme.textTheme.labelMedium!.copyWith(color: theme.colorScheme.onInverseSurface),
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 30,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index < 0 || index >= groups.length) return const SizedBox.shrink();
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(
                          groups[index].label,
                          style: theme.textTheme.bodySmall,
                        ),
                      );
                    },
                  ),
                ),
                leftTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barGroups: groups.asMap().entries.map((entry) {
                final index = entry.key;
                final group = entry.value;
                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: group.planned,
                      color: finalPlannedColor,
                      width: 12,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    BarChartRodData(
                      toY: group.actual,
                      color: finalActualColor,
                      width: 12,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildLegendItem(context, 'Planned', finalPlannedColor),
            const SizedBox(width: 24),
            _buildLegendItem(context, 'Actual', finalActualColor),
          ],
        ),
      ],
    );
  }

  Widget _buildLegendItem(BuildContext context, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  double _getMaxY() {
    if (groups.isEmpty) return 100;
    double max = 0;
    for (var group in groups) {
      if (group.planned > max) max = group.planned;
      if (group.actual > max) max = group.actual;
    }
    return max * 1.2; // Add 20% headroom
  }
}
