import 'package:christone/config/router/app_router.dart';
import 'package:christone/config/theme/app_theme.dart';
import 'package:christone/config/theme/theme_provider.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/auth/presentation/providers/auth_state.dart';
import 'package:christone/services/firebase/fcm_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChristOneApp extends ConsumerWidget {
  const ChristOneApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    // Cross-cutting reactions to the session: apply the profile's theme
    // preference on a new device and keep the push token registered.
    ref.listen<AuthState>(authProvider, (prev, next) {
      final prevUid = prev?.user?.uid;
      final user = next.user;
      if (user != null && user.uid != prevUid) {
        ref.read(themeModeProvider.notifier).applyFromProfile(user.preferredTheme);
      }
      if (user != null && user.isOnboarded) {
        ref.read(fcmServiceProvider).syncForUser(user);
      }
    });

    return MaterialApp.router(
      title: 'CHRISTOne',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
