import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';

abstract final class RouteGuards {
  static String? authGuard(BuildContext context, GoRouterState state, Ref ref) {
    final authState = ref.watch(authProvider);
    
    final isAuthRoute = state.matchedLocation == '/login' ||
        state.matchedLocation == '/signup' ||
        state.matchedLocation == '/';
        
    final isOnboardingRoute = state.matchedLocation == '/onboarding';

    if (authState.isAuthenticated && authState.user != null) {
      final user = authState.user!;
      
      if (!user.isOnboarded && !isOnboardingRoute) {
        return '/onboarding';
      }
      
      if (user.isOnboarded && isOnboardingRoute) {
        return '/home';
      }
      
      if (isAuthRoute && state.matchedLocation != '/') {
        return '/home';
      }
      return null;
    } else {
      if (!isAuthRoute) {
        return '/login';
      }
      return null;
    }
  }
}

