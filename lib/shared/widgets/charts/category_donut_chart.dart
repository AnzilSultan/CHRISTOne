import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/shared/widgets/charts/chart_utils.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Donut of amounts per category with a legend that lists amount and share.
///
/// Colours come from the theme's chart palette, keyed by the category's
/// stable palette index so a category keeps its colour across screens.
/// Entries with a non-positive amount are ignored; when nothing is left a
/// placeholder of the same height is drawn instead of an empty ring.
class CategoryDonutChart extends StatefulWidget {
  final Map<TransactionCategory, double> data;
  final double chartHeight;
  final String centerLabel;
  final String emptyMessage;

  const CategoryDonutChart({
    super.key,
    required this.data,
    this.chartHeight = 180,
    this.centerLabel = 'Total',
    this.emptyMessage = 'No spending recorded for this period.',
  });

  @override
  State<CategoryDonutChart> createState() => _CategoryDonutChartState();
}

class _CategoryDonutChartState extends State<CategoryDonutChart> {
  int _touchedIndex = -1;

  List<MapEntry<TransactionCategory, double>> get _entries {
    final list = widget.data.entries.where((e) => e.value.isFinite && e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return list;
  }

  Color _colorFor(BuildContext context, TransactionCategory category) {
    final palette = context.appColors.chartPalette;
    return palette[category.paletteIndex % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    if (entries.isEmpty) {
      return ChartPlaceholder(
        height: widget.chartHeight,
        icon: Icons.donut_large_outlined,
        message: widget.emptyMessage,
      );
    }

    final total = entries.fold(0.0, (sum, e) => sum + e.value);
    final outerRadius = widget.chartHeight / 2 - 8;
    final ringWidth = outerRadius * 0.38;
    final centerRadius = outerRadius - ringWidth - 6;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: widget.chartHeight,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: centerRadius,
                  startDegreeOffset: -90,
                  borderData: FlBorderData(show: false),
                  pieTouchData: PieTouchData(
                    touchCallback: (event, response) {
                      final section = response?.touchedSection;
                      final next = !event.isInterestedForInteractions || section == null
                          ? -1
                          : section.touchedSectionIndex;
                      if (next != _touchedIndex) setState(() => _touchedIndex = next);
                    },
                  ),
                  sections: [
                    for (var i = 0; i < entries.length; i++)
                      PieChartSectionData(
                        value: entries[i].value,
                        color: _colorFor(context, entries[i].key),
                        radius: i == _touchedIndex ? ringWidth + 6 : ringWidth,
                        showTitle: false,
                      ),
                  ],
                ),
              ),
              SizedBox(
                width: centerRadius * 2 - 8,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        (_touchedIndex >= 0 && _touchedIndex < entries.length
                                ? entries[_touchedIndex].value
                                : total)
                            .asCurrencyCompact,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Text(
                      _touchedIndex >= 0 && _touchedIndex < entries.length
                          ? entries[_touchedIndex].key.displayName
                          : widget.centerLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: ChartStyle.axisLabel(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        for (var i = 0; i < entries.length; i++)
          _LegendRow(
            category: entries[i].key,
            amount: entries[i].value,
            share: total > 0 ? entries[i].value / total : 0,
            color: _colorFor(context, entries[i].key),
            highlighted: i == _touchedIndex,
          ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  final TransactionCategory category;
  final double amount;
  final double share;
  final Color color;
  final bool highlighted;

  const _LegendRow({
    required this.category,
    required this.amount,
    required this.share,
    required this.color,
    required this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    final weight = highlighted ? FontWeight.w700 : FontWeight.w500;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(category.icon, size: 16, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              category.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.bodyMedium?.copyWith(fontWeight: weight),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            amount.asCurrency,
            style: context.textTheme.bodyMedium?.copyWith(fontWeight: weight),
          ),
          SizedBox(
            width: 44,
            child: Text(
              '${(share * 100).toStringAsFixed(0)}%',
              textAlign: TextAlign.end,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
