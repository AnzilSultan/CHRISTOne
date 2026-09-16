import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/home/domain/entities/app_notification.dart';
import 'package:christone/features/home/presentation/providers/notifications_provider.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _getIconForType(String type) {
    switch (type) {
      case 'budget':
        return Icons.account_balance_wallet_outlined;
      case 'meal':
        return Icons.restaurant_menu;
      case 'project':
        return Icons.work_outline;
      case 'event':
        return Icons.event;
      default:
        return Icons.notifications_outlined;
    }
  }

  Color _getColorForType(BuildContext context, String type) {
    switch (type) {
      case 'budget':
        return context.appColors.warning;
      case 'meal':
        return context.appColors.success;
      case 'project':
        return context.colorScheme.primary;
      case 'event':
        return context.colorScheme.tertiary;
      default:
        return context.colorScheme.primary;
    }
  }

  String _getDateGroup(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final notifDate = DateTime(dt.year, dt.month, dt.day);
    final diff = today.difference(notifDate).inDays;

    if (diff <= 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return 'Earlier';
  }

  String _formatTimeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes.clamp(1, 60)}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else {
      return DateFormat('MMM dd').format(dt);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(dynamicNotificationsProvider);
    final hasUnread = notifications.any((n) => !n.isRead);

    // Group by date
    final grouped = <String, List<AppNotification>>{};
    for (final notif in notifications) {
      final group = _getDateGroup(notif.timestamp);
      grouped.putIfAbsent(group, () => []).add(notif);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        centerTitle: true,
        actions: [
          if (hasUnread)
            TextButton(
              onPressed: () {
                ref.read(readNotificationIdsProvider.notifier).update((state) {
                  return {...state, ...notifications.map((n) => n.id)};
                });
              },
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.notifications_off_outlined,
                    size: 64,
                    color: context.colorScheme.onSurface.withValues(alpha: 0.3),
                  ),
                  SizedBox(height: AppSpacing.md),
                  Text(
                    'No notifications yet',
                    style: context.textTheme.titleMedium?.copyWith(
                      color: context.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: grouped.length,
              itemBuilder: (context, index) {
                final group = grouped.keys.elementAt(index);
                final items = grouped[group]!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.lg, AppSpacing.md, AppSpacing.sm),
                      child: Text(
                        group,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: context.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ...items.map((item) => _buildNotificationTile(context, ref, item)),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildNotificationTile(BuildContext context, WidgetRef ref, AppNotification item) {
    final typeColor = _getColorForType(context, item.type);

    return InkWell(
      onTap: () {
        if (!item.isRead) {
          ref.read(readNotificationIdsProvider.notifier).update((state) {
            return {...state, item.id};
          });
        }
      },
      child: Container(
        color: item.isRead ? null : typeColor.withValues(alpha: 0.05),
        padding: EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: typeColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getIconForType(item.type),
                color: typeColor,
                size: 24,
              ),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: context.textTheme.titleMedium?.copyWith(
                            fontWeight: item.isRead ? FontWeight.normal : FontWeight.bold,
                          ),
                        ),
                      ),
                      if (!item.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: context.colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.body,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colorScheme.onSurface.withValues(alpha: 0.8),
                    ),
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    _formatTimeAgo(item.timestamp),
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
