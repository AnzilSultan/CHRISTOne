import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:christone/config/theme/app_colors.dart';
import 'package:christone/config/theme/app_animations.dart';
import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/auth/presentation/providers/auth_state.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _minimumDelayPassed = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) {
        setState(() => _minimumDelayPassed = true);
        _tryNavigate();
      }
    });
  }

  void _tryNavigate() {
    if (_hasNavigated || !_minimumDelayPassed) return;
    final authState = ref.read(authProvider);
    if (authState.isAuthenticated) {
      _hasNavigated = true;
      context.go('/home');
    } else if (authState.isUnauthenticated || authState.hasError) {
      _hasNavigated = true;
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthState>(authProvider, (prev, next) {
      _tryNavigate();
    });

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          color: AppColors.primary,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white,
                size: 40,
              ),
            )
                .animate()
                .fadeIn(duration: AppAnimations.slow)
                .scale(
                  begin: const Offset(0.5, 0.5),
                  end: const Offset(1.0, 1.0),
                  duration: AppAnimations.slow,
                  curve: AppAnimations.emphasizedCurve,
                ),
            const SizedBox(height: 24),
            // App name
            Text(
              AppConstants.appName,
              style: context.textTheme.displayMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            )
                .animate(delay: const Duration(milliseconds: 300))
                .fadeIn(duration: AppAnimations.normal)
                .slideY(
                  begin: 0.3,
                  end: 0,
                  duration: AppAnimations.normal,
                  curve: AppAnimations.entranceCurve,
                ),
            const SizedBox(height: 8),
            Text(
              AppConstants.appTagline,
              style: context.textTheme.bodyLarge?.copyWith(
                color: Colors.white.withValues(alpha: 0.8),
              ),
            )
                .animate(delay: const Duration(milliseconds: 500))
                .fadeIn(duration: AppAnimations.normal),
          ],
        ),
      ),
    );
  }
}
