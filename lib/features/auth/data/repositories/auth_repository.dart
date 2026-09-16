import 'package:christone/core/errors/failures.dart';
import 'package:christone/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:christone/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:dartz/dartz.dart';

class AuthRepository implements AuthRepositoryInterface {
  final FirebaseAuthDatasource _datasource;

  AuthRepository({FirebaseAuthDatasource? datasource})
      : _datasource = datasource ?? FirebaseAuthDatasource();

  @override
  Stream<AppUser?> get authStateChanges =>
      _datasource.authStateChanges.map((model) => model?.toEntity());

  Future<Either<Failure, void>> _guard(
    String context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
      return const Right(null);
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, context));
    }
  }

  @override
  Future<Either<Failure, void>> signInWithEmail({
    required String email,
    required String password,
  }) =>
      _guard('signInWithEmail',
          () => _datasource.signInWithEmail(email: email, password: password));

  @override
  Future<Either<Failure, void>> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) =>
      _guard(
        'signUpWithEmail',
        () => _datasource.signUpWithEmail(
          email: email,
          password: password,
          displayName: displayName,
        ),
      );

  @override
  Future<Either<Failure, void>> signInWithGoogle() =>
      _guard('signInWithGoogle', _datasource.signInWithGoogle);

  @override
  Future<Either<Failure, void>> signOut() => _guard('signOut', _datasource.signOut);

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail(String email) =>
      _guard('sendPasswordResetEmail', () => _datasource.sendPasswordResetEmail(email));

  @override
  Future<Either<Failure, void>> updateProfile(String uid, Map<String, dynamic> fields) =>
      _guard('updateProfile', () => _datasource.updateProfile(uid, fields));

  @override
  Future<Either<Failure, void>> completeOnboarding(String uid, Map<String, dynamic> fields) =>
      _guard('completeOnboarding', () => _datasource.completeOnboarding(uid, fields));
}
