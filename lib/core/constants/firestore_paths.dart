abstract final class FirestorePaths {
  // Top-level collections
  static const String users = 'users';
  static const String meals = 'meals';
  static const String projects = 'projects';
  static const String events = 'events';
  static const String applications = 'applications';
  static const String mealPlans = 'meal_plans';

  // User subcollections
  static String userTransactions(String uid) => 'users/$uid/transactions';
  static String userMealPlans(String uid) => 'users/$uid/mealPlans';
  static String userApplications(String uid) => 'users/$uid/applications';
  static String userNotifications(String uid) => 'users/$uid/notifications';
  static String userBudgets(String uid) => 'users/$uid/budgets';
  static String userSavingsGoals(String uid) => 'users/$uid/savingsGoals';

  // Document references
  static String userDoc(String uid) => 'users/$uid';
  static String mealDoc(String mealId) => 'meals/$mealId';
  static String projectDoc(String projectId) => 'projects/$projectId';
  static String eventDoc(String eventId) => 'events/$eventId';
  static String transactionDoc(String uid, String txnId) => 'users/$uid/transactions/$txnId';
  static String mealPlanDoc(String uid, String planId) => 'users/$uid/mealPlans/$planId';
  static String applicationDoc(String uid, String appId) => 'users/$uid/applications/$appId';
  static String notificationDoc(String uid, String notifId) => 'users/$uid/notifications/$notifId';
  static String budgetDoc(String uid, String budgetId) => 'users/$uid/budgets/$budgetId';
  static String savingsGoalDoc(String uid, String goalId) => 'users/$uid/savingsGoals/$goalId';
}
