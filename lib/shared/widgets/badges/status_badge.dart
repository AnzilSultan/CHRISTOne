import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:flutter/material.dart';

enum BadgeStatus {
  pending,
  accepted,
  rejected,
  completed,
  open,
  closed,
  inProgress,
  info,
}

class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeStatus status;

  const StatusBadge({
    super.key,
    required this.label,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final color = _colorFor(context, status);
    final iconData = _iconFor(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: context.isDarkMode ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (iconData != null) ...[
            Icon(iconData, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textTheme.labelSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _colorFor(BuildContext context, BadgeStatus status) {
    switch (status) {
      case BadgeStatus.pending:
      case BadgeStatus.inProgress:
        return context.appColors.warning;
      case BadgeStatus.open:
      case BadgeStatus.accepted:
      case BadgeStatus.completed:
        return context.appColors.success;
      case BadgeStatus.rejected:
      case BadgeStatus.closed:
        return context.colorScheme.error;
      case BadgeStatus.info:
        return context.appColors.info;
    }
  }

  IconData? _iconFor(BadgeStatus status) {
    switch (status) {
      case BadgeStatus.pending:
      case BadgeStatus.inProgress:
        return Icons.hourglass_bottom_rounded;
      case BadgeStatus.accepted:
      case BadgeStatus.completed:
        return Icons.check_circle_rounded;
      case BadgeStatus.rejected:
      case BadgeStatus.closed:
        return Icons.cancel_rounded;
      case BadgeStatus.open:
        return Icons.radio_button_unchecked_rounded;
      case BadgeStatus.info:
        return Icons.info_outline_rounded;
    }
  }
}
