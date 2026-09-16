import 'package:christone/config/router/route_guards.dart';
import 'package:christone/config/theme/app_animations.dart';
import 'package:christone/config/theme/app_colors.dart';
import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/auth/presentation/providers/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Brand splash. Waits for Firebase to report the session, then hands off to
/// the router (whose guard sends un-onboarded users to onboarding).
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  static const _minimumDisplay = Duration(milliseconds: 900);
  bool _minimumDelayPassed = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(_minimumDisplay, () {
      if (!mounted) return;
      setState(() => _minimumDelayPassed = true);
      _tryNavigate(ref.read(authProvider));
    });
  }

  void _tryNavigate(AuthState authState) {
    if (_hasNavigated || !_minimumDelayPassed || !mounted) return;
    switch (authState.status) {
      case AuthStatus.initial:
        return;
      case AuthStatus.authenticated:
        _hasNavigated = true;
        context.go(RouteGuards.home);
      case AuthStatus.unauthenticated:
        _hasNavigated = true;
        context.go(RouteGuards.login);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (prev, next) => _tryNavigate(next));

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primary, AppColors.primaryContainer],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: Colors.white,
                  size: 44,
                ),
              )
                  .animate()
                  .fadeIn(duration: AppAnimations.slow)
                  .scale(
                    begin: const Offset(0.6, 0.6),
                    end: const Offset(1.0, 1.0),
                    duration: AppAnimations.slow,
                    curve: AppAnimations.emphasizedCurve,
                  ),
              const SizedBox(height: 24),
              Text(
                AppConstants.appName,
                style: context.textTheme.displayMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              )
                  .animate(delay: const Duration(milliseconds: 250))
                  .fadeIn(duration: AppAnimations.normal)
                  .slideY(begin: 0.3, end: 0, duration: AppAnimations.normal),
              const SizedBox(height: 8),
              Text(
                AppConstants.appTagline,
                style: context.textTheme.bodyLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ).animate(delay: const Duration(milliseconds: 450)).fadeIn(),
              const SizedBox(height: 40),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
              ).animate(delay: const Duration(milliseconds: 900)).fadeIn(),
            ],
          ),
        ),
      ),
    );
  }
}
