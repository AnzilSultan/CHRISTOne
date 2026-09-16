import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:christone/features/auth/data/repositories/auth_repository.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:christone/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:christone/features/auth/presentation/providers/auth_state.dart';

/// Repository provider
final authRepositoryProvider = Provider<AuthRepositoryInterface>((ref) {
  return AuthRepository();
});

/// Auth state stream provider - listens to Firebase auth state changes
final authStateStreamProvider = StreamProvider<AppUser?>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  return repo.authStateChanges;
});

/// Auth notifier provider - manages auth actions and UI state
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});

class AuthNotifier extends StateNotifier<AuthState> {
  final Ref _ref;
  late final AuthRepositoryInterface _repository;
  StreamSubscription<AppUser?>? _authSubscription;

  AuthNotifier(this._ref) : super(const AuthState.initial()) {
    _repository = _ref.read(authRepositoryProvider);
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    _authSubscription = _repository.authStateChanges.listen(
      (user) {
        if (user != null) {
          state = AuthState.authenticated(user);
        } else {
          state = const AuthState.unauthenticated();
        }
      },
      onError: (error) {
        state = AuthState.error(error.toString());
      },
    );
  }

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    state = const AuthState.loading();
    final result = await _repository.signInWithEmail(
      email: email,
      password: password,
    );
    result.fold(
      (failure) => state = AuthState.error(failure.message),
      (user) => state = AuthState.authenticated(user),
    );
  }

  Future<void> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = const AuthState.loading();
    final result = await _repository.signUpWithEmail(
      email: email,
      password: password,
      displayName: displayName,
    );
    result.fold(
      (failure) => state = AuthState.error(failure.message),
      (user) => state = AuthState.authenticated(user),
    );
  }

  Future<void> signInWithGoogle() async {
    state = const AuthState.loading();
    final result = await _repository.signInWithGoogle();
    result.fold(
      (failure) => state = AuthState.error(failure.message),
      (user) => state = AuthState.authenticated(user),
    );
  }

  Future<void> signOut() async {
    state = const AuthState.loading();
    final result = await _repository.signOut();
    result.fold(
      (failure) => state = AuthState.error(failure.message),
      (_) => state = const AuthState.unauthenticated(),
    );
  }

  Future<void> sendPasswordResetEmail(String email) async {
    final result = await _repository.sendPasswordResetEmail(email);
    result.fold(
      (failure) => state = AuthState.error(failure.message),
      (_) {},  // Success handled by UI showing a snackbar
    );
  }

  Future<void> updateProfile(AppUser user) async {
    final result = await _repository.updateProfile(user);
    result.fold(
      (failure) => state = AuthState.error(failure.message),
      (updatedUser) => state = AuthState.authenticated(updatedUser),
    );
  }

  void clearError() {
    if (state.hasError) {
      state = const AuthState.unauthenticated();
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
