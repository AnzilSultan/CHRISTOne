import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

class UserModel extends AppUser {
  const UserModel({
    required super.uid,
    required super.email,
    required super.displayName,
    super.preferredName,
    super.photoUrl,
    super.phoneNumber,
    super.createdAt,
    super.lastLoginAt,
    super.updatedAt,
    super.department,
    super.yearOfStudy,
    super.registerNumber,
    super.campus,
    super.residentType,
    super.monthlyBudget,
    super.weeklyMealBudget,
    super.preferredCurrency,
    super.mealPreference,
    super.preferredTheme,
    super.notificationPrefs,
    super.isOnboarded,
    super.profileExists,
    super.fcmToken,
  });

  static DateTime? _date(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    return null;
  }

  static double? _positiveDouble(dynamic value) {
    if (value is num && value > 0) return value.toDouble();
    return null;
  }

  static String? _nonEmpty(dynamic value) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    return null;
  }

  factory UserModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return UserModel(
      uid: doc.id,
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String? ?? '',
      preferredName: _nonEmpty(data['preferredName']),
      photoUrl: _nonEmpty(data['photoUrl']),
      phoneNumber: _nonEmpty(data['phoneNumber']),
      createdAt: _date(data['createdAt']),
      lastLoginAt: _date(data['lastLoginAt']),
      updatedAt: _date(data['updatedAt']),
      department: _nonEmpty(data['department']),
      yearOfStudy: (data['yearOfStudy'] as num?)?.toInt(),
      registerNumber: _nonEmpty(data['registerNumber']),
      campus: _nonEmpty(data['campus']),
      residentType: _nonEmpty(data['residentType']),
      monthlyBudget: _positiveDouble(data['monthlyBudget']),
      weeklyMealBudget: _positiveDouble(data['weeklyMealBudget']),
      preferredCurrency: data['preferredCurrency'] as String? ?? 'INR',
      mealPreference: _nonEmpty(data['mealPreference']),
      preferredTheme: data['preferredTheme'] as String? ?? 'system',
      notificationPrefs: NotificationPrefs.fromMap(
        (data['notificationPrefs'] as Map?)?.cast<String, dynamic>(),
      ),
      isOnboarded: data['isOnboarded'] as bool? ?? false,
      profileExists: true,
      fcmToken: _nonEmpty(data['fcmToken']),
    );
  }

  /// Minimal profile for an authenticated account whose users/{uid} document
  /// does not exist yet.
  factory UserModel.fromFirebaseUser(fb.User user) {
    return UserModel(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? '',
      photoUrl: user.photoURL,
      profileExists: false,
      isOnboarded: false,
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
      updatedAt: user.updatedAt,
      department: user.department,
      yearOfStudy: user.yearOfStudy,
      registerNumber: user.registerNumber,
      campus: user.campus,
      residentType: user.residentType,
      monthlyBudget: user.monthlyBudget,
      weeklyMealBudget: user.weeklyMealBudget,
      preferredCurrency: user.preferredCurrency,
      mealPreference: user.mealPreference,
      preferredTheme: user.preferredTheme,
      notificationPrefs: user.notificationPrefs,
      isOnboarded: user.isOnboarded,
      profileExists: user.profileExists,
      fcmToken: user.fcmToken,
    );
  }

  /// Document written when an account is created. Timestamps are set by the
  /// server.
  static Map<String, dynamic> createMap({
    required String email,
    required String displayName,
    String? photoUrl,
  }) {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'preferredCurrency': 'INR',
      'preferredTheme': 'system',
      'isOnboarded': false,
      'notificationPrefs': const NotificationPrefs().toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'lastLoginAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  AppUser toEntity() => this;
}
