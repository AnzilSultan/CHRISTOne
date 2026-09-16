import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/notifications/domain/entities/app_notification.dart';
import 'package:christone/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _iconFor(NotificationType type) {
    switch (type) {
      case NotificationType.budget:
        return Icons.account_balance_wallet_rounded;
      case NotificationType.meal:
        return Icons.restaurant_rounded;
      case NotificationType.project:
        return Icons.work_rounded;
      case NotificationType.event:
        return Icons.event_rounded;
      case NotificationType.transaction:
        return Icons.receipt_long_rounded;
      case NotificationType.general:
        return Icons.notifications_rounded;
    }
  }

  Color _colorFor(BuildContext context, NotificationType type) {
    switch (type) {
      case NotificationType.budget:
        return context.appColors.warning;
      case NotificationType.meal:
        return context.appColors.success;
      case NotificationType.project:
        return context.appColors.savings;
      case NotificationType.event:
        return context.appColors.info;
      case NotificationType.transaction:
        return context.colorScheme.primary;
      case NotificationType.general:
        return context.colorScheme.onSurfaceVariant;
    }
  }

  String _group(DateTime date) {
    if (date.isToday) return 'Today';
    if (date.isYesterday) return 'Yesterday';
    return 'Earlier';
  }

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.isNegative || diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return date.formattedShort;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsProvider);
    final uid = ref.watch(currentUidProvider);
    final unread = ref.watch(unreadNotificationCountProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (unread > 0 && uid != null)
            TextButton(
              onPressed: () async {
                final result =
                    await ref.read(notificationsRepositoryProvider).markAllRead(uid);
                if (!context.mounted) return;
                result.fold(
                  (f) => AppSnackbar.showError(context, f.message),
                  (_) => AppSnackbar.show(context, 'All notifications marked as read'),
                );
              },
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: notificationsAsync.when(
        loading: () => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ShimmerLoading.list(count: 5),
        ),
        error: (error, _) => ErrorState(
          error: error,
          onRetry: () => ref.invalidate(notificationsProvider),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'No notifications yet',
              message:
                  'Budget alerts, application updates and event confirmations will show up here.',
            );
          }

          final groups = <String, List<AppNotification>>{};
          for (final n in items) {
            groups.putIfAbsent(_group(n.createdAt), () => []).add(n);
          }
          final order = ['Today', 'Yesterday', 'Earlier'].where(groups.containsKey).toList();

          return RefreshIndicator(
            onRefresh: () => ref.refresh(notificationsProvider.future),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxxl),
              itemCount: order.fold<int>(0, (sum, g) => sum + 1 + groups[g]!.length),
              itemBuilder: (context, index) {
                var cursor = index;
                for (final group in order) {
                  if (cursor == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
                      child: Text(
                        group,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    );
                  }
                  cursor -= 1;
                  final list = groups[group]!;
                  if (cursor < list.length) {
                    final n = list[cursor];
                    return _NotificationTile(
                      notification: n,
                      icon: _iconFor(n.type),
                      color: _colorFor(context, n.type),
                      timeLabel: _timeAgo(n.createdAt),
                      onTap: () async {
                        if (uid != null && !n.isRead) {
                          await ref.read(notificationsRepositoryProvider).markRead(uid, n.id);
                        }
                        if (n.route != null && context.mounted) {
                          context.push(n.route!);
                        }
                      },
                      onDismissed: uid == null
                          ? null
                          : () async {
                              final result = await ref
                                  .read(notificationsRepositoryProvider)
                                  .delete(uid, n.id);
                              if (!context.mounted) return;
                              result.fold(
                                (f) => AppSnackbar.showError(context, f.message),
                                (_) {},
                              );
                            },
                    );
                  }
                  cursor -= list.length;
                }
                return const SizedBox.shrink();
              },
            ),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.icon,
    required this.color,
    required this.timeLabel,
    required this.onTap,
    this.onDismissed,
  });

  final AppNotification notification;
  final IconData icon;
  final Color color;
  final String timeLabel;
  final VoidCallback onTap;
  final VoidCallback? onDismissed;

  @override
  Widget build(BuildContext context) {
    final tile = Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      color: notification.isRead
          ? null
          : context.colorScheme.primary.withValues(alpha: context.isDarkMode ? 0.12 : 0.06),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(
          notification.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.titleSmall?.copyWith(
            fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.w700,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Text(
            notification.body,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              timeLabel,
              style: context.textTheme.labelSmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
            if (!notification.isRead) ...[
              const SizedBox(height: 6),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: context.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    if (onDismissed == null) return tile;
    return Dismissible(
      key: ValueKey('notification-${notification.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.lg, bottom: AppSpacing.sm),
        child: Icon(Icons.delete_outline_rounded, color: context.colorScheme.error),
      ),
      onDismissed: (_) => onDismissed!(),
      child: tile,
    );
  }
}
