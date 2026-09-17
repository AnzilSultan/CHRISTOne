import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/home/domain/services/home_greeting.dart';
import 'package:christone/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:christone/shared/widgets/avatars/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Greeting, academic subtitle, notification bell with unread badge and the
/// profile avatar. Everything shown comes from the live profile stream.
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final unread = ref.watch(unreadNotificationCountProvider);
    final greeting = HomeGreeting.forTime(DateTime.now());
    final name = user?.greetingName ?? 'Student';
    final subtitle = user?.academicSummary ?? user?.campus;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$greeting, $name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              if (subtitle != null && subtitle.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        IconButton(
          tooltip: unread > 0 ? '$unread unread notifications' : 'Notifications',
          onPressed: () => context.pushNamed(RouteNames.notifications),
          icon: Badge.count(
            count: unread,
            isLabelVisible: unread > 0,
            child: const Icon(Icons.notifications_outlined),
          ),
        ),
        UserAvatar(
          imageUrl: user?.photoUrl,
          name: user?.nameOrEmail,
          size: 44,
          onTap: () => context.pushNamed(RouteNames.profile),
        ),
      ],
    );
  }
}
