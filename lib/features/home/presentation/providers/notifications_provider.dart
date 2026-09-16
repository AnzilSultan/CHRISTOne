import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/campus/presentation/providers/campus_provider.dart';
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/features/dashboard/presentation/providers/firebase_providers.dart';
import 'package:christone/features/home/domain/entities/app_notification.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';

final readNotificationIdsProvider = StateProvider<Set<String>>((ref) => {});

final dynamicNotificationsProvider = Provider<List<AppNotification>>((ref) {
  final authState = ref.watch(authProvider);
  final user = authState.user;
  final readIds = ref.watch(readNotificationIdsProvider);

  final List<AppNotification> notifs = [];

  if (user != null) {
    // 1. Applications updates
    final applicationsAsync = ref.watch(myApplicationsProvider(user.uid));
    applicationsAsync.whenData((apps) {
      for (final app in apps) {
        final notifId = 'app_${app.id}_${app.status.name}';
        notifs.add(
          AppNotification(
            id: notifId,
            title: 'Application: ${app.projectTitle}',
            body: 'Status: ${app.status.displayName}. Submitted on ${DateFormat('MMM dd').format(app.appliedAt)}.',
            type: 'project',
            timestamp: app.appliedAt,
            isRead: readIds.contains(notifId),
            metadata: {'applicationId': app.id, 'projectId': app.projectId},
          ),
        );
      }
    });

    // 2. Meal Plan Status
    final mealPlanAsync = ref.watch(currentMealPlanProvider(user.uid));
    mealPlanAsync.whenData((plan) {
      if (plan != null) {
        final notifId = 'mealplan_${plan.id}';
        notifs.add(
          AppNotification(
            id: notifId,
            title: 'Weekly Meal Plan Active',
            body: 'Total planned meals cost: ₹${plan.estimatedCost.toStringAsFixed(0)} across active slots.',
            type: 'meal',
            timestamp: plan.createdAt,
            isRead: readIds.contains(notifId),
          ),
        );
      }
    });

    // 3. Budget Alerts
    final budgetAsync = ref.watch(currentBudgetProvider);
    final expenseAsync = ref.watch(totalExpenseProvider);
    final budget = budgetAsync.value;
    final totalSpent = expenseAsync.value ?? 0.0;

    if (budget != null && budget.totalBudget > 0) {
      final ratio = totalSpent / budget.totalBudget;
      if (ratio >= 0.8) {
        final notifId = 'budget_alert_critical_${(ratio * 10).floor()}';
        notifs.add(
          AppNotification(
            id: notifId,
            title: 'Budget Alert (Threshold Exceeded)',
            body: 'You have spent ${(ratio * 100).toStringAsFixed(0)}% of your monthly budget (₹${totalSpent.toStringAsFixed(0)} / ₹${budget.totalBudget.toStringAsFixed(0)}).',
            type: 'budget',
            timestamp: DateTime.now().subtract(const Duration(hours: 1)),
            isRead: readIds.contains(notifId),
          ),
        );
      } else if (ratio >= 0.5) {
        final notifId = 'budget_alert_warning_${(ratio * 10).floor()}';
        notifs.add(
          AppNotification(
            id: notifId,
            title: 'Budget Milestone',
            body: 'You have utilized ${(ratio * 100).toStringAsFixed(0)}% of your monthly budget.',
            type: 'budget',
            timestamp: DateTime.now().subtract(const Duration(hours: 4)),
            isRead: readIds.contains(notifId),
          ),
        );
      }
    }
  }

  // 4. Upcoming Campus Events
  final eventsAsync = ref.watch(eventsProvider);
  eventsAsync.whenData((events) {
    for (final event in events.take(2)) {
      final notifId = 'event_${event.id}';
      notifs.add(
        AppNotification(
          id: notifId,
          title: 'Campus Event: ${event.title}',
          body: 'Happening at ${event.venue} on ${DateFormat('MMM dd').format(event.eventDate)} ${event.time ?? ''}.',
          type: 'event',
          timestamp: event.eventDate.subtract(const Duration(days: 1)),
          isRead: readIds.contains(notifId),
          metadata: {'eventId': event.id},
        ),
      );
    }
  });

  // Sort descending by timestamp
  notifs.sort((a, b) => b.timestamp.compareTo(a.timestamp));
  return notifs;
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  final notifs = ref.watch(dynamicNotificationsProvider);
  return notifs.where((n) => !n.isRead).length;
});
