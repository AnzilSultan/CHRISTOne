import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'route_names.dart';
import 'route_guards.dart';

// Auth screens
import 'package:christone/features/auth/presentation/screens/splash_screen.dart';
import 'package:christone/features/auth/presentation/screens/login_screen.dart';
import 'package:christone/features/auth/presentation/screens/signup_screen.dart';
import 'package:christone/features/auth/presentation/screens/onboarding_screen.dart';

// Home screens
import 'package:christone/features/home/presentation/screens/home_screen.dart';
import 'package:christone/features/home/presentation/screens/notifications_screen.dart';

// Meals screens
import 'package:christone/features/meals/presentation/screens/meals_screen.dart';
import 'package:christone/features/meals/presentation/screens/meal_detail_screen.dart';
import 'package:christone/features/meals/presentation/screens/meal_planner_screen.dart';
import 'package:christone/features/meals/presentation/screens/budget_input_screen.dart';
import 'package:christone/features/meals/presentation/screens/offers_screen.dart';

// Campus screens
import 'package:christone/features/campus/presentation/screens/campus_screen.dart';
import 'package:christone/features/campus/presentation/screens/project_detail_screen.dart';
import 'package:christone/features/campus/presentation/screens/event_detail_screen.dart';
import 'package:christone/features/campus/presentation/screens/application_form_screen.dart';
import 'package:christone/features/campus/presentation/screens/my_applications_screen.dart';
import 'package:christone/features/campus/presentation/screens/community_lunch_screen.dart';

// Dashboard screens
import 'package:christone/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:christone/features/dashboard/presentation/screens/transactions_screen.dart';
import 'package:christone/features/dashboard/presentation/screens/add_transaction_screen.dart';
import 'package:christone/features/dashboard/presentation/screens/savings_screen.dart';
import 'package:christone/features/dashboard/presentation/screens/analytics_screen.dart';

// Profile screens
import 'package:christone/features/profile/presentation/screens/profile_screen.dart';
import 'package:christone/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:christone/features/profile/presentation/screens/settings_screen.dart';

import 'package:christone/shared/widgets/modals/transaction_modal.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    redirect: (context, state) => RouteGuards.authGuard(context, state, ref),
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
                    path: 'budget',
                    name: RouteNames.budgetInput,
                    builder: (context, state) => const BudgetInputScreen(),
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
                      projectTitle: state.uri.queryParameters['title'] ?? '',
                    ),
                  ),
                  GoRoute(
                    path: 'my-applications',
                    name: RouteNames.myApplications,
                    builder: (context, state) => const MyApplicationsScreen(),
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
                    path: 'add',
                    name: RouteNames.addTransaction,
                    builder: (context, state) => const AddTransactionScreen(),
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
  const _ScaffoldWithNavBar({
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showTransactionModal(context);
        },
        backgroundColor: const Color(0xFF1DB954),
        foregroundColor: Colors.white,
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 32),
      ),
      bottomNavigationBar: SafeArea(
        child: BottomAppBar(
          padding: EdgeInsets.zero,
          shape: const CircularNotchedRectangle(),
          notchMargin: 8.0,
          clipBehavior: Clip.antiAlias,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(child: _buildNavItem(context, 0, Icons.home_outlined, Icons.home_rounded, 'Home')),
              Expanded(child: _buildNavItem(context, 1, Icons.restaurant_menu_outlined, Icons.restaurant_menu_rounded, 'Meals')),
              const SizedBox(width: 48), // Space for FAB
              Expanded(child: _buildNavItem(context, 2, Icons.school_outlined, Icons.school_rounded, 'Campus')),
              Expanded(child: _buildNavItem(context, 3, Icons.dashboard_outlined, Icons.dashboard_rounded, 'Dashboard')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, int index, IconData icon, IconData selectedIcon, String label) {
    final isSelected = navigationShell.currentIndex == index;
    final theme = Theme.of(context);
    
    return InkWell(
      onTap: () {
        navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 2.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? selectedIcon : icon,
              color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
