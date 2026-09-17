import 'dart:developer' as developer;

import 'package:christone/config/theme/app_animations.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/features/campus/presentation/providers/campus_provider.dart';
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/features/home/presentation/widgets/budget_hero_card.dart';
import 'package:christone/features/home/presentation/widgets/campus_highlights_section.dart';
import 'package:christone/features/home/presentation/widgets/home_header.dart';
import 'package:christone/features/home/presentation/widgets/quick_actions_row.dart';
import 'package:christone/features/home/presentation/widgets/recent_activity_section.dart';
import 'package:christone/features/home/presentation/widgets/recommended_meals_section.dart';
import 'package:christone/features/home/presentation/widgets/todays_meals_section.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:christone/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The front page: every figure and list comes from a live provider, and
/// each section carries its own loading, empty and error states.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  /// Space for the shell's docked centre button and bottom bar.
  static const double _bottomClearance = 96;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(transactionsProvider);
    ref.invalidate(currentWeekMealPlanProvider);
    ref.invalidate(mealsProvider);
    ref.invalidate(combosProvider);
    ref.invalidate(upcomingEventsProvider);
    ref.invalidate(allProjectsProvider);
    ref.invalidate(notificationsProvider);
    try {
      await Future.wait([
        ref.read(transactionsProvider.future),
        ref.read(currentWeekMealPlanProvider.future),
        ref.read(mealsProvider.future),
        ref.read(upcomingEventsProvider.future),
        ref.read(allProjectsProvider.future),
      ]);
    } catch (e, st) {
      // Each section renders its own ErrorState; nothing more to surface here.
      developer.log('Home refresh failed', error: e, stackTrace: st, name: 'christone');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const sections = <Widget>[
      HomeHeader(),
      SizedBox(height: AppSpacing.lg),
      BudgetHeroCard(),
      SizedBox(height: AppSpacing.lg),
      QuickActionsRow(),
      SizedBox(height: AppSpacing.xl),
      TodaysMealsSection(),
      SizedBox(height: AppSpacing.xl),
      RecommendedMealsSection(),
      SizedBox(height: AppSpacing.xl),
      RecentActivitySection(),
      SizedBox(height: AppSpacing.xl),
      CampusHighlightsSection(),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              _bottomClearance,
            ),
            children: [
              for (var i = 0; i < sections.length; i++) _Entrance(order: i ~/ 2, child: sections[i]),
            ],
          ),
        ),
      ),
    );
  }
}

/// Subtle staggered fade-and-rise applied once per section on first build.
class _Entrance extends StatelessWidget {
  final int order;
  final Widget child;

  const _Entrance({required this.order, required this.child});

  @override
  Widget build(BuildContext context) {
    return child
        .animate(delay: Duration(milliseconds: 40 * order))
        .fadeIn(duration: AppAnimations.normal, curve: AppAnimations.entranceCurve)
        .slideY(begin: 0.04, end: 0, duration: AppAnimations.normal, curve: AppAnimations.entranceCurve);
  }
}
