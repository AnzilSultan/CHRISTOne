import 'package:flutter/material.dart';
import 'package:christone/config/theme/app_radius.dart';

enum BadgeStatus {
  pending,
  accepted,
  rejected,
  completed,
  open,
  closed,
  inProgress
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
    final theme = Theme.of(context);
    final colorPair = _getStatusColors(theme, status);
    final iconData = _getStatusIcon(status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colorPair.backgroundColor,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (iconData != null) ...[
            Icon(
              iconData,
              size: 14,
              color: colorPair.textColor,
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorPair.textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  ({Color backgroundColor, Color textColor}) _getStatusColors(ThemeData theme, BadgeStatus status) {
    switch (status) {
      case BadgeStatus.pending:
      case BadgeStatus.inProgress:
      case BadgeStatus.open:
        return (
          backgroundColor: Colors.orange.withValues(alpha: 0.1),
          textColor: Colors.orange.shade800,
        );
      case BadgeStatus.accepted:
      case BadgeStatus.completed:
        return (
          backgroundColor: Colors.green.withValues(alpha: 0.1),
          textColor: Colors.green.shade800,
        );
      case BadgeStatus.rejected:
      case BadgeStatus.closed:
        return (
          backgroundColor: theme.colorScheme.errorContainer,
          textColor: theme.colorScheme.onErrorContainer,
        );
    }
  }

  IconData? _getStatusIcon(BadgeStatus status) {
    switch (status) {
      case BadgeStatus.pending:
      case BadgeStatus.inProgress:
        return Icons.hourglass_bottom;
      case BadgeStatus.accepted:
      case BadgeStatus.completed:
        return Icons.check_circle;
      case BadgeStatus.rejected:
      case BadgeStatus.closed:
        return Icons.cancel;
      case BadgeStatus.open:
        return Icons.radio_button_unchecked;
    }
  }
}
