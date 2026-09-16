import 'package:christone/core/constants/app_options.dart';

/// Notification preferences persisted at users/{uid}.notificationPrefs.
class NotificationPrefs {
  final bool push;
  final bool budgetAlerts;
  final bool mealReminders;
  final bool campusUpdates;

  const NotificationPrefs({
    this.push = true,
    this.budgetAlerts = true,
    this.mealReminders = true,
    this.campusUpdates = true,
  });

  factory NotificationPrefs.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const NotificationPrefs();
    return NotificationPrefs(
      push: map['push'] as bool? ?? true,
      budgetAlerts: map['budgetAlerts'] as bool? ?? true,
      mealReminders: map['mealReminders'] as bool? ?? true,
      campusUpdates: map['campusUpdates'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() => {
        'push': push,
        'budgetAlerts': budgetAlerts,
        'mealReminders': mealReminders,
        'campusUpdates': campusUpdates,
      };

  NotificationPrefs copyWith({
    bool? push,
    bool? budgetAlerts,
    bool? mealReminders,
    bool? campusUpdates,
  }) {
    return NotificationPrefs(
      push: push ?? this.push,
      budgetAlerts: budgetAlerts ?? this.budgetAlerts,
      mealReminders: mealReminders ?? this.mealReminders,
      campusUpdates: campusUpdates ?? this.campusUpdates,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationPrefs &&
      other.push == push &&
      other.budgetAlerts == budgetAlerts &&
      other.mealReminders == mealReminders &&
      other.campusUpdates == campusUpdates;

  @override
  int get hashCode => Object.hash(push, budgetAlerts, mealReminders, campusUpdates);
}

/// The signed-in student's profile, mirrored live from users/{uid}.
///
/// [profileExists] is false while a Firebase Auth account has no Firestore
/// document yet (right after sign-up, or after a failed profile write); the
/// onboarding flow creates the document in that case.
class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final String? preferredName;
  final String? photoUrl;
  final String? phoneNumber;
  final DateTime? createdAt;
  final DateTime? lastLoginAt;
  final DateTime? updatedAt;

  // Academic
  final String? department;
  final int? yearOfStudy;
  final String? registerNumber;
  final String? campus;
  final String? residentType;

  // Financial
  final double? monthlyBudget;
  final double? weeklyMealBudget;
  final String preferredCurrency;

  // Preferences
  final String? mealPreference;
  final String preferredTheme;
  final NotificationPrefs notificationPrefs;

  // Status
  final bool isOnboarded;
  final bool profileExists;
  final String? fcmToken;

  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.preferredName,
    this.photoUrl,
    this.phoneNumber,
    this.createdAt,
    this.lastLoginAt,
    this.updatedAt,
    this.department,
    this.yearOfStudy,
    this.registerNumber,
    this.campus,
    this.residentType,
    this.monthlyBudget,
    this.weeklyMealBudget,
    this.preferredCurrency = 'INR',
    this.mealPreference,
    this.preferredTheme = 'system',
    this.notificationPrefs = const NotificationPrefs(),
    this.isOnboarded = false,
    this.profileExists = true,
    this.fcmToken,
  });

  /// Name used in greetings: preferred name, else first word of the display
  /// name, else a neutral fallback.
  String get greetingName {
    final preferred = preferredName?.trim();
    if (preferred != null && preferred.isNotEmpty) return preferred;
    final display = displayName.trim();
    if (display.isNotEmpty) return display.split(' ').first;
    return 'Student';
  }

  String get nameOrEmail => displayName.trim().isNotEmpty ? displayName.trim() : email;

  bool get hasMonthlyBudget => (monthlyBudget ?? 0) > 0;
  bool get hasWeeklyMealBudget => (weeklyMealBudget ?? 0) > 0;
  bool get isVegetarian => AppOptions.isVegetarianPreference(mealPreference);

  String? get academicSummary {
    if (department == null && yearOfStudy == null) return null;
    final parts = <String>[
      if (department != null) department!,
      if (yearOfStudy != null) 'Year $yearOfStudy',
    ];
    return parts.join(' • ');
  }

  AppUser copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? preferredName,
    String? photoUrl,
    String? phoneNumber,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    DateTime? updatedAt,
    String? department,
    int? yearOfStudy,
    String? registerNumber,
    String? campus,
    String? residentType,
    double? monthlyBudget,
    double? weeklyMealBudget,
    String? preferredCurrency,
    String? mealPreference,
    String? preferredTheme,
    NotificationPrefs? notificationPrefs,
    bool? isOnboarded,
    bool? profileExists,
    String? fcmToken,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      preferredName: preferredName ?? this.preferredName,
      photoUrl: photoUrl ?? this.photoUrl,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      updatedAt: updatedAt ?? this.updatedAt,
      department: department ?? this.department,
      yearOfStudy: yearOfStudy ?? this.yearOfStudy,
      registerNumber: registerNumber ?? this.registerNumber,
      campus: campus ?? this.campus,
      residentType: residentType ?? this.residentType,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      weeklyMealBudget: weeklyMealBudget ?? this.weeklyMealBudget,
      preferredCurrency: preferredCurrency ?? this.preferredCurrency,
      mealPreference: mealPreference ?? this.mealPreference,
      preferredTheme: preferredTheme ?? this.preferredTheme,
      notificationPrefs: notificationPrefs ?? this.notificationPrefs,
      isOnboarded: isOnboarded ?? this.isOnboarded,
      profileExists: profileExists ?? this.profileExists,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppUser &&
          other.uid == uid &&
          other.email == email &&
          other.displayName == displayName &&
          other.preferredName == preferredName &&
          other.photoUrl == photoUrl &&
          other.phoneNumber == phoneNumber &&
          other.updatedAt == updatedAt &&
          other.department == department &&
          other.yearOfStudy == yearOfStudy &&
          other.registerNumber == registerNumber &&
          other.campus == campus &&
          other.residentType == residentType &&
          other.monthlyBudget == monthlyBudget &&
          other.weeklyMealBudget == weeklyMealBudget &&
          other.mealPreference == mealPreference &&
          other.preferredTheme == preferredTheme &&
          other.notificationPrefs == notificationPrefs &&
          other.isOnboarded == isOnboarded &&
          other.profileExists == profileExists &&
          other.fcmToken == fcmToken;

  @override
  int get hashCode => Object.hash(
        uid,
        email,
        displayName,
        preferredName,
        photoUrl,
        phoneNumber,
        updatedAt,
        department,
        yearOfStudy,
        registerNumber,
        campus,
        residentType,
        monthlyBudget,
        weeklyMealBudget,
        mealPreference,
        preferredTheme,
        notificationPrefs,
        isOnboarded,
        profileExists,
      );

  @override
  String toString() =>
      'AppUser(uid: $uid, email: $email, onboarded: $isOnboarded, profileExists: $profileExists)';
}
