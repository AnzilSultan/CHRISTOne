class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final String? preferredName;
  final String? photoUrl;
  final String? phoneNumber;
  final DateTime createdAt;
  final DateTime lastLoginAt;
  
  // Academic Info
  final String? department;
  final int? yearOfStudy;
  final String? registerNumber;
  final String? campus;
  
  // Preferences
  final double monthlyBudget;
  final String preferredCurrency;
  final String? mealPreference;
  final String? residentType; // Hosteller or Day Scholar
  final String preferredTheme;
  
  // Status
  final bool isOnboarded;

  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.preferredName,
    this.photoUrl,
    this.phoneNumber,
    required this.createdAt,
    required this.lastLoginAt,
    this.department,
    this.yearOfStudy,
    this.registerNumber,
    this.campus,
    this.monthlyBudget = 15000.0,
    this.preferredCurrency = 'INR',
    this.mealPreference,
    this.residentType,
    this.preferredTheme = 'system',
    this.isOnboarded = false,
  });

  AppUser copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? preferredName,
    String? photoUrl,
    String? phoneNumber,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    String? department,
    int? yearOfStudy,
    String? registerNumber,
    String? campus,
    double? monthlyBudget,
    String? preferredCurrency,
    String? mealPreference,
    String? residentType,
    String? preferredTheme,
    bool? isOnboarded,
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
      department: department ?? this.department,
      yearOfStudy: yearOfStudy ?? this.yearOfStudy,
      registerNumber: registerNumber ?? this.registerNumber,
      campus: campus ?? this.campus,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      preferredCurrency: preferredCurrency ?? this.preferredCurrency,
      mealPreference: mealPreference ?? this.mealPreference,
      residentType: residentType ?? this.residentType,
      preferredTheme: preferredTheme ?? this.preferredTheme,
      isOnboarded: isOnboarded ?? this.isOnboarded,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppUser &&
          runtimeType == other.runtimeType &&
          uid == other.uid;

  @override
  int get hashCode => uid.hashCode;

  @override
  String toString() => 'AppUser(uid: $uid, email: $email, displayName: $displayName)';
}
