import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';

class UserModel extends AppUser {
  const UserModel({
    required super.uid,
    required super.email,
    required super.displayName,
    super.preferredName,
    super.photoUrl,
    super.phoneNumber,
    required super.createdAt,
    required super.lastLoginAt,
    super.department,
    super.yearOfStudy,
    super.registerNumber,
    super.campus,
    super.monthlyBudget,
    super.preferredCurrency,
    super.mealPreference,
    super.residentType,
    super.preferredTheme,
    super.isOnboarded,
  });

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return UserModel(
      uid: doc.id,
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      preferredName: data['preferredName'] as String?,
      photoUrl: data['photoUrl'] as String?,
      phoneNumber: data['phoneNumber'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastLoginAt: (data['lastLoginAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      department: data['department'] as String?,
      yearOfStudy: data['yearOfStudy'] as int?,
      registerNumber: data['registerNumber'] as String?,
      campus: data['campus'] as String?,
      monthlyBudget: (data['monthlyBudget'] as num?)?.toDouble() ?? 15000.0,
      preferredCurrency: data['preferredCurrency'] as String? ?? 'INR',
      mealPreference: data['mealPreference'] as String?,
      residentType: data['residentType'] as String?,
      preferredTheme: data['preferredTheme'] as String? ?? 'system',
      isOnboarded: data['isOnboarded'] as bool? ?? false,
    );
  }

  factory UserModel.fromEntity(AppUser user) {
    return UserModel(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      preferredName: user.preferredName,
      photoUrl: user.photoUrl,
      phoneNumber: user.phoneNumber,
      createdAt: user.createdAt,
      lastLoginAt: user.lastLoginAt,
      department: user.department,
      yearOfStudy: user.yearOfStudy,
      registerNumber: user.registerNumber,
      campus: user.campus,
      monthlyBudget: user.monthlyBudget,
      preferredCurrency: user.preferredCurrency,
      mealPreference: user.mealPreference,
      residentType: user.residentType,
      preferredTheme: user.preferredTheme,
      isOnboarded: user.isOnboarded,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'preferredName': preferredName,
      'photoUrl': photoUrl,
      'phoneNumber': phoneNumber,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLoginAt': Timestamp.fromDate(lastLoginAt),
      'department': department,
      'yearOfStudy': yearOfStudy,
      'registerNumber': registerNumber,
      'campus': campus,
      'monthlyBudget': monthlyBudget,
      'preferredCurrency': preferredCurrency,
      'mealPreference': mealPreference,
      'residentType': residentType,
      'preferredTheme': preferredTheme,
      'isOnboarded': isOnboarded,
    };
  }

  AppUser toEntity() {
    return AppUser(
      uid: uid,
      email: email,
      displayName: displayName,
      preferredName: preferredName,
      photoUrl: photoUrl,
      phoneNumber: phoneNumber,
      createdAt: createdAt,
      lastLoginAt: lastLoginAt,
      department: department,
      yearOfStudy: yearOfStudy,
      registerNumber: registerNumber,
      campus: campus,
      monthlyBudget: monthlyBudget,
      preferredCurrency: preferredCurrency,
      mealPreference: mealPreference,
      residentType: residentType,
      preferredTheme: preferredTheme,
      isOnboarded: isOnboarded,
    );
  }
}
