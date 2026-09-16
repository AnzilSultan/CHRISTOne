import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class PieChartSection {
  final String label;
  final double value;
  final Color color;

  const PieChartSection({
    required this.label,
    required this.value,
    required this.color,
  });
}

class CategoryPieChart extends StatefulWidget {
  final List<PieChartSection> sections;
  final String? centerText;
  final double radius;
  final double height;

  const CategoryPieChart({
    super.key,
    required this.sections,
    this.centerText,
    this.radius = 50,
    this.height = 200,
  });

  @override
  State<CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<CategoryPieChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.height,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (widget.centerText != null)
                Text(
                  widget.centerText!,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              PieChart(
                PieChartData(
                  pieTouchData: PieTouchData(
                    touchCallback: (FlTouchEvent event, pieTouchResponse) {
                      setState(() {
                        if (!event.isInterestedForInteractions ||
                            pieTouchResponse == null ||
                            pieTouchResponse.touchedSection == null) {
                          touchedIndex = -1;
                          return;
                        }
                        touchedIndex = pieTouchResponse.touchedSection!.touchedSectionIndex;
                      });
                    },
                  ),
                  borderData: FlBorderData(show: false),
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: widget.sections.asMap().entries.map((entry) {
                    final isTouched = entry.key == touchedIndex;
                    final section = entry.value;
                    final currentRadius = isTouched ? widget.radius + 10 : widget.radius;

                    return PieChartSectionData(
                      color: section.color,
                      value: section.value,
                      title: '',
                      radius: currentRadius,
                      badgeWidget: isTouched
                          ? Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(4),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.1),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                              child: Text(
                                section.value.toStringAsFixed(0),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            )
                          : null,
                      badgePositionPercentageOffset: 1.1,
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: widget.sections.map((section) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: section.color,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  section.label,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }
}
