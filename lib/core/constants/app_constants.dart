/// Fixed configuration values for the app.
///
/// These are UI/config constants only. Anything that describes a user's
/// financial situation (budgets, spending, income) must come from Firestore.
abstract final class AppConstants {
  static const String appName = 'CHRISTOne';
  static const String appTagline = 'Student Financial Wellbeing';
  static const String universityName = 'CHRIST University';
  static const String currencySymbol = '₹';
  static const String currencyCode = 'INR';

  /// Validation bounds for the monthly budget a student can set.
  static const int minMonthlyBudget = 1000;
  static const int maxMonthlyBudget = 200000;

  /// Validation bounds for the weekly meal budget.
  static const int minWeeklyMealBudget = 200;
  static const int maxWeeklyMealBudget = 20000;

  /// Suggested share of the monthly budget to reserve for food. Used only as a
  /// pre-filled suggestion that the student can change; never persisted
  /// without their confirmation.
  static const double suggestedFoodShare = 0.4;

  /// Average number of weeks in a month (365 / 12 / 7).
  static const double weeksPerMonth = 4.345;

  /// Breakfast + lunch + dinner for seven days.
  static const int mealsPerWeek = 21;

  static const int recentTransactionsLimit = 5;
  static const int homeUpcomingEventsLimit = 5;

  /// Budget usage thresholds (fraction of monthly budget) at which the app
  /// records a budget alert notification.
  static const double budgetWarningThreshold = 0.8;
  static const double budgetExceededThreshold = 1.0;

  /// Public OAuth web client id for Google Sign-In on web (from Firebase).
  static const String googleWebClientId =
      '428416492734-os4oh25fkfdmtatqtnmpiugsuj3g6buh.apps.googleusercontent.com';
}
