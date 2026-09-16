import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:christone/features/notifications/domain/entities/app_notification.dart';
import 'package:christone/features/notifications/domain/repositories/notifications_repository_interface.dart';
import 'package:christone/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final budgetAlertServiceProvider = Provider<BudgetAlertService>((ref) {
  return BudgetAlertService(ref.watch(notificationsRepositoryProvider));
});

/// Records a budget alert notification when month-to-date spending crosses
/// 80% or 100% of the monthly budget. Alert ids are keyed by month so each
/// threshold fires at most once per month.
class BudgetAlertService {
  final INotificationsRepository _notifications;

  BudgetAlertService(this._notifications);

  static String warningId(DateTime month) => 'budget_warning_${_monthKey(month)}';
  static String exceededId(DateTime month) => 'budget_exceeded_${_monthKey(month)}';

  static String _monthKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}';

  /// Returns the threshold that was crossed (0.8 or 1.0) or null.
  static double? thresholdCrossed({
    required double monthToDateExpense,
    required double? monthlyBudget,
  }) {
    if (monthlyBudget == null || monthlyBudget <= 0) return null;
    final usage = monthToDateExpense / monthlyBudget;
    if (usage >= AppConstants.budgetExceededThreshold) return AppConstants.budgetExceededThreshold;
    if (usage >= AppConstants.budgetWarningThreshold) return AppConstants.budgetWarningThreshold;
    return null;
  }

  Future<void> evaluate({
    required AppUser user,
    required double monthToDateExpense,
    DateTime? now,
  }) async {
    if (!user.notificationPrefs.budgetAlerts) return;
    final budget = user.monthlyBudget;
    final threshold = thresholdCrossed(
      monthToDateExpense: monthToDateExpense,
      monthlyBudget: budget,
    );
    if (threshold == null || budget == null) return;

    final month = now ?? DateTime.now();
    if (threshold >= AppConstants.budgetExceededThreshold) {
      await _notifications.push(
        user.uid,
        id: exceededId(month),
        title: 'Monthly budget exceeded',
        body:
            'You have spent ${monthToDateExpense.asCurrency} against a budget of ${budget.asCurrency} this month.',
        type: NotificationType.budget,
        route: '/dashboard',
      );
    } else {
      final remaining = budget - monthToDateExpense;
      await _notifications.push(
        user.uid,
        id: warningId(month),
        title: '80% of your budget used',
        body:
            'Only ${remaining.asCurrency} of your ${budget.asCurrency} monthly budget is left. Consider slowing down discretionary spending.',
        type: NotificationType.budget,
        route: '/dashboard',
      );
    }
  }
}
