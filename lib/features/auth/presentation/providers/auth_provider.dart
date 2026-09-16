import 'dart:async';

import 'package:christone/core/errors/failures.dart';
import 'package:christone/features/auth/data/repositories/auth_repository.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:christone/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:christone/features/auth/presentation/providers/auth_state.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authRepositoryProvider = Provider<AuthRepositoryInterface>((ref) {
  return AuthRepository();
});

/// The single source of truth for the session and the live profile.
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(authRepositoryProvider));
});

/// Convenience selectors so widgets rebuild only when what they use changes.
final currentUserProvider = Provider<AppUser?>((ref) {
  return ref.watch(authProvider.select((s) => s.user));
});

final currentUidProvider = Provider<String?>((ref) {
  return ref.watch(authProvider.select((s) => s.user?.uid));
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepositoryInterface _repository;
  StreamSubscription<AppUser?>? _subscription;

  AuthNotifier(this._repository) : super(const AuthState.initial()) {
    _listen();
  }

  void _listen() {
    _subscription = _repository.authStateChanges.listen(
      (user) {
        if (user == null) {
          state = state.copyWith(status: AuthStatus.unauthenticated, clearUser: true);
        } else {
          state = state.copyWith(status: AuthStatus.authenticated, user: user);
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        final failure = mapErrorToFailure(error, stackTrace, 'authStateChanges');
        if (state.user != null) {
          state = state.copyWith(errorMessage: failure.message);
        } else {
          state = AuthState(
            status: AuthStatus.unauthenticated,
            errorMessage: failure.message,
          );
        }
      },
    );
  }

  /// Runs an auth action, exposing progress via [AuthState.isBusy] and any
  /// failure via [AuthState.errorMessage]. Returns true on success.
  Future<bool> _run(Future<Either<Failure, void>> Function() action) async {
    state = state.copyWith(isBusy: true, clearError: true);
    final result = await action();
    return result.fold(
      (failure) {
        final cancelled = failure is AuthFailure && failure.isCancelled;
        state = state.copyWith(
          isBusy: false,
          errorMessage: cancelled ? null : failure.message,
          clearError: cancelled,
        );
        return false;
      },
      (_) {
        state = state.copyWith(isBusy: false);
        return true;
      },
    );
  }

  Future<bool> signInWithEmail({required String email, required String password}) =>
      _run(() => _repository.signInWithEmail(email: email, password: password));

  Future<bool> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) =>
      _run(() => _repository.signUpWithEmail(
            email: email,
            password: password,
            displayName: displayName,
          ));

  Future<bool> signInWithGoogle() => _run(_repository.signInWithGoogle);

  Future<bool> signOut() => _run(_repository.signOut);

  /// Returns the failure (null on success) so the caller can show inline
  /// feedback without touching global error state.
  Future<Failure?> sendPasswordResetEmail(String email) async {
    final result = await _repository.sendPasswordResetEmail(email);
    return result.fold((f) => f, (_) => null);
  }

  Future<Failure?> updateProfile(Map<String, dynamic> fields) async {
    final uid = state.user?.uid;
    if (uid == null) return const AuthFailure('Please sign in again to continue.');
    final result = await _repository.updateProfile(uid, fields);
    return result.fold((f) => f, (_) => null);
  }

  Future<Failure?> completeOnboarding(Map<String, dynamic> fields) async {
    final uid = state.user?.uid;
    if (uid == null) return const AuthFailure('Please sign in again to continue.');
    final result = await _repository.completeOnboarding(uid, fields);
    return result.fold((f) => f, (_) => null);
  }

  void clearError() {
    if (state.hasError) state = state.copyWith(clearError: true);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
