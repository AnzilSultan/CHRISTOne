import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/features/campus/domain/entities/event.dart';
import 'package:christone/features/campus/presentation/providers/campus_provider.dart';
import 'package:christone/shared/widgets/cards/gradient_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Hero banner pointing at the Community Lunch screen, with the next
/// scheduled lunch when one is known.
class CommunityLunchBanner extends ConsumerWidget {
  const CommunityLunchBanner({super.key});

  String _subtitle(AsyncValue<List<Event>> lunches) {
    return lunches.when(
      loading: () => 'Loading the schedule...',
      error: (_, __) => 'Tap to see the schedule.',
      data: (items) {
        if (items.isEmpty) return 'No lunch scheduled yet. Tap to learn more.';
        final next = items.first;
        return 'Next: ${next.eventDate.dayOfWeekShort}, ${next.eventDate.formattedShort} - ${next.venue}';
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lunches = ref.watch(communityLunchEventsProvider);
    return GradientCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: () => context.pushNamed(RouteNames.communityLunch),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.lunch_dining_rounded, size: 26),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Community Lunch',
                  style: context.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  _subtitle(lunches),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
