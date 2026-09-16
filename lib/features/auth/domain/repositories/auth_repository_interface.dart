import 'package:dartz/dartz.dart';
import 'package:christone/core/errors/failures.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';

abstract class AuthRepositoryInterface {
  /// Stream of auth state changes
  Stream<AppUser?> get authStateChanges;

  /// Get current user, null if not authenticated
  Future<AppUser?> get currentUser;

  /// Sign in with email and password
  Future<Either<Failure, AppUser>> signInWithEmail({
    required String email,
    required String password,
  });

  /// Create a new account with email, password, and display name
  Future<Either<Failure, AppUser>> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  });

  /// Sign in with Google
  Future<Either<Failure, AppUser>> signInWithGoogle();

  /// Sign out
  Future<Either<Failure, void>> signOut();

  /// Send password reset email
  Future<Either<Failure, void>> sendPasswordResetEmail(String email);

  /// Update user profile in Firestore
  Future<Either<Failure, AppUser>> updateProfile(AppUser user);

  /// Delete account
  Future<Either<Failure, void>> deleteAccount();
}
