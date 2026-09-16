import 'package:christone/config/router/route_guards.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:christone/features/auth/presentation/providers/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const onboarded = AppUser(uid: 'u1', email: 'a@b.c', displayName: 'A', isOnboarded: true);
  const fresh = AppUser(uid: 'u2', email: 'x@y.z', displayName: 'X');

  group('RouteGuards.redirectFor', () {
    test('holds every route on splash while the session is unknown', () {
      const state = AuthState.initial();
      expect(RouteGuards.redirectFor('/', state), isNull);
      expect(RouteGuards.redirectFor('/home', state), '/');
      expect(RouteGuards.redirectFor('/login', state), '/');
      expect(RouteGuards.redirectFor('/campus/project/abc', state), '/');
    });

    test('sends signed-out users to login except on auth routes', () {
      const state = AuthState(status: AuthStatus.unauthenticated);
      expect(RouteGuards.redirectFor('/login', state), isNull);
      expect(RouteGuards.redirectFor('/signup', state), isNull);
      expect(RouteGuards.redirectFor('/', state), isNull);
      expect(RouteGuards.redirectFor('/home', state), '/login');
      expect(RouteGuards.redirectFor('/onboarding', state), '/login');
      expect(RouteGuards.redirectFor('/settings', state), '/login');
    });

    test('forces onboarding for accounts that have not completed it', () {
      const state = AuthState(status: AuthStatus.authenticated, user: fresh);
      expect(RouteGuards.redirectFor('/home', state), '/onboarding');
      expect(RouteGuards.redirectFor('/login', state), '/onboarding');
      expect(RouteGuards.redirectFor('/dashboard', state), '/onboarding');
      expect(RouteGuards.redirectFor('/onboarding', state), isNull);
    });

    test('keeps onboarded users out of auth and onboarding routes', () {
      const state = AuthState(status: AuthStatus.authenticated, user: onboarded);
      expect(RouteGuards.redirectFor('/home', state), isNull);
      expect(RouteGuards.redirectFor('/meals/planner', state), isNull);
      expect(RouteGuards.redirectFor('/login', state), '/home');
      expect(RouteGuards.redirectFor('/signup', state), '/home');
      expect(RouteGuards.redirectFor('/onboarding', state), '/home');
      expect(RouteGuards.redirectFor('/', state), isNull);
    });

    test('a transient action error never logs the user out', () {
      const state = AuthState(
        status: AuthStatus.authenticated,
        user: onboarded,
        errorMessage: 'Profile update failed',
      );
      expect(state.isAuthenticated, isTrue);
      expect(RouteGuards.redirectFor('/profile/edit', state), isNull);
    });
  });

  group('AuthState', () {
    test('copyWith can clear the user and the error explicitly', () {
      const state = AuthState(status: AuthStatus.authenticated, user: onboarded, errorMessage: 'x');
      final cleared = state.copyWith(status: AuthStatus.unauthenticated, clearUser: true, clearError: true);
      expect(cleared.user, isNull);
      expect(cleared.errorMessage, isNull);
      expect(cleared.isUnauthenticated, isTrue);
    });

    test('needsOnboarding reflects the profile flag', () {
      expect(const AuthState(status: AuthStatus.authenticated, user: fresh).needsOnboarding, isTrue);
      expect(const AuthState(status: AuthStatus.authenticated, user: onboarded).needsOnboarding, isFalse);
    });
  });
}
