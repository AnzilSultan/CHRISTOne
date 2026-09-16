import 'package:christone/features/auth/presentation/providers/auth_state.dart';
import 'package:go_router/go_router.dart';

abstract final class RouteGuards {
  static const splash = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const onboarding = '/onboarding';
  static const home = '/home';

  static String? authGuard(GoRouterState state, AuthState auth) =>
      redirectFor(state.matchedLocation, auth);

  /// Pure redirect logic: given the current auth state and the requested
  /// location, return where the user must go (or null to allow).
  static String? redirectFor(String location, AuthState auth) {
    final isSplash = location == splash;
    final isAuthRoute = location == login || location == signup;
    final isOnboarding = location == onboarding;

    switch (auth.status) {
      case AuthStatus.initial:
        // Session unknown: hold on the splash screen until Firebase reports.
        return isSplash ? null : splash;
      case AuthStatus.unauthenticated:
        return (isSplash || isAuthRoute) ? null : login;
      case AuthStatus.authenticated:
        final user = auth.user;
        if (user == null) return isSplash ? null : login;
        if (!user.isOnboarded) {
          return isOnboarding ? null : onboarding;
        }
        if (isOnboarding || isAuthRoute) return home;
        return null;
    }
  }
}
