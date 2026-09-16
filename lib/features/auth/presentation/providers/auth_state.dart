import 'package:christone/features/auth/domain/entities/app_user.dart';

enum AuthStatus {
  /// Firebase has not reported the session yet (cold start).
  initial,
  authenticated,
  unauthenticated,
}

/// Auth session + live profile. `errorMessage` is transient feedback for the
/// last auth action; it never affects [status], so a failed action can never
/// log a signed-in user out.
class AuthState {
  final AuthStatus status;
  final AppUser? user;
  final bool isBusy;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.isBusy = false,
    this.errorMessage,
  });

  const AuthState.initial() : this();

  bool get isInitial => status == AuthStatus.initial;
  bool get isAuthenticated => status == AuthStatus.authenticated && user != null;
  bool get isUnauthenticated => status == AuthStatus.unauthenticated;
  bool get needsOnboarding => isAuthenticated && !user!.isOnboarded;
  bool get hasError => errorMessage != null;

  /// Kept for existing call sites that only care about "an action is running".
  bool get isLoading => isBusy;

  AuthState copyWith({
    AuthStatus? status,
    AppUser? user,
    bool clearUser = false,
    bool? isBusy,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: clearUser ? null : (user ?? this.user),
      isBusy: isBusy ?? this.isBusy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthState &&
          other.status == status &&
          other.user == user &&
          other.isBusy == isBusy &&
          other.errorMessage == errorMessage;

  @override
  int get hashCode => Object.hash(status, user, isBusy, errorMessage);

  @override
  String toString() =>
      'AuthState(status: $status, user: ${user?.uid}, busy: $isBusy, error: $errorMessage)';
}
