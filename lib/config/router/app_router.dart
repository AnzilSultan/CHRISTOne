import 'package:christone/config/router/route_guards.dart';
import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/auth/presentation/screens/login_screen.dart';
import 'package:christone/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:christone/features/auth/presentation/screens/signup_screen.dart';
import 'package:christone/features/auth/presentation/screens/splash_screen.dart';
import 'package:christone/features/campus/presentation/screens/application_form_screen.dart';
import 'package:christone/features/campus/presentation/screens/campus_screen.dart';
import 'package:christone/features/campus/presentation/screens/community_lunch_screen.dart';
import 'package:christone/features/campus/presentation/screens/event_detail_screen.dart';
import 'package:christone/features/campus/presentation/screens/my_applications_screen.dart';
import 'package:christone/features/campus/presentation/screens/my_registrations_screen.dart';
import 'package:christone/features/campus/presentation/screens/project_detail_screen.dart';
import 'package:christone/features/dashboard/presentation/screens/analytics_screen.dart';
import 'package:christone/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:christone/features/dashboard/presentation/screens/savings_screen.dart';
import 'package:christone/features/dashboard/presentation/screens/transactions_screen.dart';
import 'package:christone/features/home/presentation/screens/home_screen.dart';
import 'package:christone/features/meals/presentation/screens/meal_detail_screen.dart';
import 'package:christone/features/meals/presentation/screens/meal_planner_screen.dart';
import 'package:christone/features/meals/presentation/screens/meals_screen.dart';
import 'package:christone/features/meals/presentation/screens/offers_screen.dart';
import 'package:christone/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:christone/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:christone/features/profile/presentation/screens/profile_screen.dart';
import 'package:christone/features/profile/presentation/screens/settings_screen.dart';
import 'package:christone/shared/widgets/modals/transaction_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Bridges auth changes into GoRouter's `refreshListenable` so redirects are
/// re-evaluated in place (the router itself is created exactly once).
class AuthRouterRefresh extends ChangeNotifier {
  late final void Function() _remove;
  String? _lastKey;

  AuthRouterRefresh(AuthNotifier notifier) {
    _remove = notifier.addListener((state) {
      final key = '${state.status}|${state.user?.uid}|${state.user?.isOnboarded}';
      if (key == _lastKey) return;
      _lastKey = key;
      notifyListeners();
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _remove();
    super.dispose();
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = AuthRouterRefresh(ref.watch(authProvider.notifier));
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: RouteGuards.splash,
    refreshListenable: refresh,
    redirect: (context, state) => RouteGuards.authGuard(state, ref.read(authProvider)),
    routes: [
      GoRoute(
        path: '/',
        name: RouteNames.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        name: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: RouteNames.signup,
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: RouteNames.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: RouteNames.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/notifications',
        name: RouteNames.notifications,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: RouteNames.profile,
        builder: (context, state) => const ProfileScreen(),
        routes: [
          GoRoute(
            path: 'edit',
            name: RouteNames.editProfile,
            builder: (context, state) => const EditProfileScreen(),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _ScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Home
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                name: RouteNames.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          // Branch 1: Meals
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/meals',
                name: RouteNames.meals,
                builder: (context, state) => const MealsScreen(),
                routes: [
                  GoRoute(
                    path: 'detail/:id',
                    name: RouteNames.mealDetail,
                    builder: (context, state) => MealDetailScreen(
                      mealId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'planner',
                    name: RouteNames.mealPlanner,
                    builder: (context, state) => const MealPlannerScreen(),
                  ),
                  GoRoute(
                    path: 'offers',
                    name: RouteNames.offers,
                    builder: (context, state) => const OffersScreen(),
                  ),
                ],
              ),
            ],
          ),
          // Branch 2: Campus
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/campus',
                name: RouteNames.campus,
                builder: (context, state) => const CampusScreen(),
                routes: [
                  GoRoute(
                    path: 'project/:id',
                    name: RouteNames.projectDetail,
                    builder: (context, state) => ProjectDetailScreen(
                      projectId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'event/:id',
                    name: RouteNames.eventDetail,
                    builder: (context, state) => EventDetailScreen(
                      eventId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'apply/:id',
                    name: RouteNames.applicationForm,
                    builder: (context, state) => ApplicationFormScreen(
                      projectId: state.pathParameters['id']!,
                    ),
                  ),
                  GoRoute(
                    path: 'my-applications',
                    name: RouteNames.myApplications,
                    builder: (context, state) => const MyApplicationsScreen(),
                  ),
                  GoRoute(
                    path: 'my-registrations',
                    name: RouteNames.myRegistrations,
                    builder: (context, state) => const MyRegistrationsScreen(),
                  ),
                  GoRoute(
                    path: 'community-lunch',
                    name: RouteNames.communityLunch,
                    builder: (context, state) => const CommunityLunchScreen(),
                  ),
                ],
              ),
            ],
          ),
          // Branch 3: Dashboard
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/dashboard',
                name: RouteNames.dashboard,
                builder: (context, state) => const DashboardScreen(),
                routes: [
                  GoRoute(
                    path: 'transactions',
                    name: RouteNames.transactions,
                    builder: (context, state) => const TransactionsScreen(),
                  ),
                  GoRoute(
                    path: 'savings',
                    name: RouteNames.savings,
                    builder: (context, state) => const SavingsScreen(),
                  ),
                  GoRoute(
                    path: 'analytics',
                    name: RouteNames.analytics,
                    builder: (context, state) => const AnalyticsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});

class _ScaffoldWithNavBar extends StatelessWidget {
  const _ScaffoldWithNavBar({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: navigationShell,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: _AddTransactionFab(
        onPressed: () => showTransactionModal(context),
      ),
      bottomNavigationBar: BottomAppBar(
        padding: EdgeInsets.zero,
        height: 64,
        color: theme.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shadowColor: theme.colorScheme.shadow.withValues(alpha: 0.2),
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Expanded(child: _NavItem(shell: navigationShell, index: 0, icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: 'Home')),
            Expanded(child: _NavItem(shell: navigationShell, index: 1, icon: Icons.restaurant_menu_outlined, selectedIcon: Icons.restaurant_menu_rounded, label: 'Meals')),
            const SizedBox(width: 72),
            Expanded(child: _NavItem(shell: navigationShell, index: 2, icon: Icons.school_outlined, selectedIcon: Icons.school_rounded, label: 'Campus')),
            Expanded(child: _NavItem(shell: navigationShell, index: 3, icon: Icons.insights_outlined, selectedIcon: Icons.insights_rounded, label: 'Dashboard')),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.shell,
    required this.index,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final StatefulNavigationShell shell;
  final int index;
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final isSelected = shell.currentIndex == index;
    final theme = Theme.of(context);
    final color = isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        onTap: () => shell.goBranch(index, initialLocation: index == shell.currentIndex),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.xxs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Icon(
                  isSelected ? selectedIcon : icon,
                  key: ValueKey(isSelected),
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The centre "+" action: a circular, elevated Material 3 button that scales
/// on press and opens the shared transaction modal.
class _AddTransactionFab extends StatefulWidget {
  const _AddTransactionFab({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_AddTransactionFab> createState() => _AddTransactionFabState();
}

class _AddTransactionFabState extends State<_AddTransactionFab> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: 'Add transaction',
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapCancel: () => setState(() => _pressed = false),
        onTapUp: (_) => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.9 : 1.0,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: FloatingActionButton(
            heroTag: 'add-transaction-fab',
            onPressed: widget.onPressed,
            tooltip: 'Add transaction',
            backgroundColor: colorScheme.primary,
            foregroundColor: Colors.white,
            elevation: 6,
            highlightElevation: 2,
            shape: const CircleBorder(),
            child: const Icon(Icons.add_rounded, size: 32),
          ),
        ),
      ),
    );
  }
}
