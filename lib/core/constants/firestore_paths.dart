/// Single source of truth for Firestore collection and document paths.
///
/// Layout:
///   Public catalogue (read-only for clients): vendors, meals, combos, offers,
///   projects, events.
///   Private data lives under users/{uid}/... so security rules can isolate it
///   by the authenticated UID.
abstract final class FirestorePaths {
  // Top-level collections
  static const String users = 'users';
  static const String vendors = 'vendors';
  static const String meals = 'meals';
  static const String combos = 'combos';
  static const String offers = 'offers';
  static const String projects = 'projects';
  static const String events = 'events';

  // Per-user subcollection names
  static const String transactions = 'transactions';
  static const String mealPlans = 'mealPlans';
  static const String applications = 'applications';
  static const String registrations = 'registrations';
  static const String notifications = 'notifications';
  static const String savingsGoals = 'savingsGoals';

  // Document paths
  static String userDoc(String uid) => '$users/$uid';
  static String vendorDoc(String id) => '$vendors/$id';
  static String mealDoc(String id) => '$meals/$id';
  static String comboDoc(String id) => '$combos/$id';
  static String offerDoc(String id) => '$offers/$id';
  static String projectDoc(String id) => '$projects/$id';
  static String eventDoc(String id) => '$events/$id';

  // Per-user subcollection paths
  static String userTransactions(String uid) => '$users/$uid/$transactions';
  static String userMealPlans(String uid) => '$users/$uid/$mealPlans';
  static String userApplications(String uid) => '$users/$uid/$applications';
  static String userRegistrations(String uid) => '$users/$uid/$registrations';
  static String userNotifications(String uid) => '$users/$uid/$notifications';
  static String userSavingsGoals(String uid) => '$users/$uid/$savingsGoals';

  static String transactionDoc(String uid, String id) =>
      '${userTransactions(uid)}/$id';
  static String mealPlanDoc(String uid, String weekKey) =>
      '${userMealPlans(uid)}/$weekKey';
  static String applicationDoc(String uid, String projectId) =>
      '${userApplications(uid)}/$projectId';
  static String registrationDoc(String uid, String eventId) =>
      '${userRegistrations(uid)}/$eventId';
  static String notificationDoc(String uid, String id) =>
      '${userNotifications(uid)}/$id';
  static String savingsGoalDoc(String uid, String id) =>
      '${userSavingsGoals(uid)}/$id';
}
