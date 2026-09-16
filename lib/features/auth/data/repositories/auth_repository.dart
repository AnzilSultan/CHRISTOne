import 'package:dartz/dartz.dart';
import 'package:christone/core/errors/failures.dart';
import 'package:christone/core/errors/exceptions.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:christone/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:christone/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:christone/features/auth/data/models/user_model.dart';

class AuthRepository implements AuthRepositoryInterface {
  final FirebaseAuthDatasource _datasource;

  AuthRepository({FirebaseAuthDatasource? datasource})
      : _datasource = datasource ?? FirebaseAuthDatasource();

  @override
  Stream<AppUser?> get authStateChanges =>
      _datasource.authStateChanges.map((model) => model?.toEntity());

  @override
  Future<AppUser?> get currentUser async {
    final model = await _datasource.currentUser;
    return model?.toEntity();
  }

  @override
  Future<Either<Failure, AppUser>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final model = await _datasource.signInWithEmail(
        email: email,
        password: password,
      );
      return Right(model.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure.fromCode(e.code ?? ''));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AppUser>> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final model = await _datasource.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
      );
      return Right(model.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure.fromCode(e.code ?? ''));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AppUser>> signInWithGoogle() async {
    try {
      final model = await _datasource.signInWithGoogle();
      return Right(model.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await _datasource.signOut();
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail(String email) async {
    try {
      await _datasource.sendPasswordResetEmail(email);
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AppUser>> updateProfile(AppUser user) async {
    try {
      final model = await _datasource.updateProfile(UserModel.fromEntity(user));
      return Right(model.toEntity());
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount() async {
    try {
      await _datasource.deleteAccount();
      return const Right(null);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message, code: e.code));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
