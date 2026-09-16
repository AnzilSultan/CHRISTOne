import 'package:christone/core/errors/failures.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:dartz/dartz.dart';

abstract class AuthRepositoryInterface {
  /// Live auth + profile state. Null when signed out.
  Stream<AppUser?> get authStateChanges;

  Future<Either<Failure, void>> signInWithEmail({
    required String email,
    required String password,
  });

  Future<Either<Failure, void>> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  });

  Future<Either<Failure, void>> signInWithGoogle();

  Future<Either<Failure, void>> signOut();

  Future<Either<Failure, void>> sendPasswordResetEmail(String email);

  /// Updates only the given profile fields on users/{uid}.
  Future<Either<Failure, void>> updateProfile(String uid, Map<String, dynamic> fields);

  /// Persists onboarding answers and marks the profile as onboarded.
  Future<Either<Failure, void>> completeOnboarding(String uid, Map<String, dynamic> fields);
}
