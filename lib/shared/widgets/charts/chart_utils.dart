import 'dart:math' as math;

import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:flutter/material.dart';

/// Rounds [value] up to a "nice" number (1, 2, 2.5, 5 or 10 times a power of
/// ten) so axis labels stay readable. Non-positive or non-finite input yields
/// [fallback].
double niceCeiling(double value, {double fallback = 100}) {
  if (!value.isFinite || value <= 0) return fallback;
  final exponent = (math.log(value) / math.ln10).floor();
  final base = math.pow(10, exponent).toDouble();
  final fraction = value / base;
  final double nice;
  if (fraction <= 1) {
    nice = 1;
  } else if (fraction <= 2) {
    nice = 2;
  } else if (fraction <= 2.5) {
    nice = 2.5;
  } else if (fraction <= 5) {
    nice = 5;
  } else {
    nice = 10;
  }
  return nice * base;
}

/// Upper bound for a value axis: the nice ceiling of the largest value with
/// roughly ten percent of headroom. Ignores NaN/infinite values.
double axisMax(Iterable<double> values) {
  var max = 0.0;
  for (final v in values) {
    if (v.isFinite && v > max) max = v;
  }
  return niceCeiling(max * 1.1);
}

/// True when there is nothing meaningful to draw.
bool allZero(Iterable<double> values) => values.every((v) => !v.isFinite || v <= 0);

/// Shared styling for axis labels, tooltips and grid lines so every chart
/// reads the same way in light and dark mode.
abstract final class ChartStyle {
  static TextStyle axisLabel(BuildContext context) =>
      (context.textTheme.labelSmall ?? const TextStyle(fontSize: 11)).copyWith(
        color: context.colorScheme.onSurfaceVariant,
      );

  static TextStyle tooltip(BuildContext context) =>
      (context.textTheme.labelMedium ?? const TextStyle(fontSize: 12)).copyWith(
        color: context.colorScheme.onInverseSurface,
        fontWeight: FontWeight.w600,
      );

  static Color tooltipBackground(BuildContext context) => context.colorScheme.inverseSurface;

  static Color gridLine(BuildContext context) =>
      context.colorScheme.outlineVariant.withValues(alpha: 0.6);
}

/// Fixed-height stand-in drawn instead of an empty chart box.
class ChartPlaceholder extends StatelessWidget {
  final double height;
  final IconData icon;
  final String message;

  const ChartPlaceholder({
    super.key,
    required this.height,
    required this.message,
    this.icon = Icons.insights_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 36, color: context.colorScheme.onSurfaceVariant),
              const SizedBox(height: AppSpacing.sm),
              Text(
                message,
                textAlign: TextAlign.center,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A coloured swatch followed by a label, for chart legends.
class ChartLegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const ChartLegendItem({super.key, required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ChartStyle.axisLabel(context),
          ),
        ),
      ],
    );
  }
}
