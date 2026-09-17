import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/dashboard/domain/services/financial_insight_service.dart';
import 'package:flutter/material.dart';

/// A single insight, tinted by its tone (positive, warning or info).
class InsightCard extends StatelessWidget {
  final FinancialInsight insight;

  const InsightCard({super.key, required this.insight});

  Color _toneColor(BuildContext context) {
    final colors = context.appColors;
    switch (insight.tone) {
      case InsightTone.positive:
        return colors.success;
      case InsightTone.warning:
        return colors.warning;
      case InsightTone.info:
        return colors.info;
    }
  }

  IconData get _icon {
    switch (insight.tone) {
      case InsightTone.positive:
        return Icons.check_circle_outline_rounded;
      case InsightTone.warning:
        return Icons.warning_amber_rounded;
      case InsightTone.info:
        return Icons.lightbulb_outline_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final tone = _toneColor(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: context.isDarkMode ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border(left: BorderSide(color: tone, width: 4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_icon, color: tone, size: 22),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight.title,
                  style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  insight.message,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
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
