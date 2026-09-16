import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_animations.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/campus/presentation/providers/campus_provider.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart' as entity;
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/features/dashboard/presentation/providers/firebase_providers.dart';
import 'package:christone/features/home/presentation/providers/notifications_provider.dart';
import 'package:christone/features/meals/domain/entities/meal_plan.dart';
import 'package:christone/features/meals/presentation/providers/meals_provider.dart';
import 'package:christone/shared/widgets/avatars/user_avatar.dart';
import 'package:christone/shared/widgets/cards/gradient_card.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import 'package:christone/shared/widgets/modals/transaction_modal.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  Future<void> _handleRefresh() async {
    // Simulate refresh
    await Future.delayed(AppAnimations.normal);
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      return 'Good morning';
    } else if (hour < 17) {
      return 'Good afternoon';
    } else {
      return 'Good evening';
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    // displayName is non-nullable String on AppUser, so only user itself can be null
    final firstName = user?.displayName.split(' ').first ?? 'Student';
    
    final budgetAsync = ref.watch(currentBudgetProvider);
    final transactionsAsync = ref.watch(recentTransactionsProvider);
    final totalExpenseAsync = ref.watch(totalExpenseProvider);
    final AsyncValue<MealPlan?> mealPlanAsync = user != null
        ? ref.watch(currentMealPlanProvider(user.uid))
        : const AsyncValue<MealPlan?>.data(null);
    final eventsAsync = ref.watch(eventsProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _handleRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_getGreeting()},',
                          style: context.textTheme.titleMedium?.copyWith(
                            color: context.colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                        ),
                        Text(
                          firstName,
                          style: context.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: context.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Consumer(
                          builder: (context, ref, _) {
                            final unreadCount = ref.watch(unreadNotificationCountProvider);
                            return IconButton(
                              icon: Badge(
                                isLabelVisible: unreadCount > 0,
                                label: Text('$unreadCount'),
                                child: const Icon(Icons.notifications_outlined),
                              ),
                              onPressed: () => context.pushNamed(RouteNames.notifications),
                            );
                          },
                        ),
                        SizedBox(width: AppSpacing.xs),
                        GestureDetector(
                          onTap: () => context.pushNamed(RouteNames.profile),
                          child: UserAvatar(
                            imageUrl: user?.photoUrl,
                            name: user?.displayName ?? 'Student',
                            size: 50,
                          ),
                        ),
                      ],
                    ),
                  ],
                ).animate().fade(duration: AppAnimations.normal).slideY(begin: -0.2, end: 0, curve: AppAnimations.entranceCurve),
                
                SizedBox(height: AppSpacing.lg),

                // Budget Overview
                budgetAsync.when(
                  data: (budget) => GradientCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Monthly Budget',
                          style: context.textTheme.titleMedium?.copyWith(
                            color: Colors.white.withValues(alpha: 0.9),
                          ),
                        ),
                        SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Remaining',
                                  style: context.textTheme.bodySmall?.copyWith(color: Colors.white70),
                                ),
                                Text(
                                  '₹${(budget.totalBudget - (totalExpenseAsync.value ?? 0)).toStringAsFixed(0)}',
                                  style: context.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Spent / Total',
                                  style: context.textTheme.bodySmall?.copyWith(color: Colors.white70),
                                ),
                                Text(
                                  '₹${(totalExpenseAsync.value ?? 0).toStringAsFixed(0)} / ₹${budget.totalBudget.toStringAsFixed(0)}',
                                  style: context.textTheme.titleMedium?.copyWith(color: Colors.white),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate(delay: 100.ms).fade(duration: AppAnimations.normal).slideY(begin: 0.2, curve: AppAnimations.entranceCurve),
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Text('Error loading budget: $err'),
                ),

                SizedBox(height: AppSpacing.lg),

                // Quick Actions
                SectionHeader(title: 'Quick Actions')
                    .animate(delay: 200.ms).fade().slideX(),
                SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildActionChip(context, Icons.add_circle_outline, 'Expense', () {
                        showTransactionModal(context);
                      }),
                      SizedBox(width: AppSpacing.sm),
                      _buildActionChip(context, Icons.restaurant_menu, 'Meal Plan', () {}),
                      SizedBox(width: AppSpacing.sm),
                      _buildActionChip(context, Icons.work_outline, 'Projects', () {}),
                      SizedBox(width: AppSpacing.sm),
                      _buildActionChip(context, Icons.local_offer_outlined, 'Offers', () {}),
                    ],
                  ),
                ).animate(delay: 300.ms).fade(duration: AppAnimations.normal).scale(curve: AppAnimations.entranceCurve),

                SizedBox(height: AppSpacing.lg),

                // Today's Meals
                SectionHeader(
                  title: 'Today\'s Meals',
                  actionLabel: 'View All',
                  onAction: () {},
                ).animate(delay: 400.ms).fade().slideX(),
                SizedBox(height: AppSpacing.sm),
                SizedBox(height: AppSpacing.sm),
                mealPlanAsync.when(
                  data: (mealPlan) {
                    if (mealPlan == null) {
                      return const Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: Text('No meals planned for today.'),
                      );
                    }
                    final todayStr = DateFormat('E').format(DateTime.now()); // e.g. "Mon"
                    final todayMeals = mealPlan.dailyMeals[todayStr] ?? <String>[];
                    if (todayMeals.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: Text('No meals planned for today.'),
                      );
                    }
                    
                    // We only have string IDs or names in dailyMeals. We assume they are names for now as a fallback
                    // or we map them. 
                    return SizedBox(
                      height: 120,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: todayMeals.length,
                        itemBuilder: (context, index) {
                          // Very basic mapping for the UI
                          final mealName = todayMeals[index];
                          final slotName = index == 0 ? 'Breakfast' : (index == 1 ? 'Lunch' : 'Dinner');
                          final timeSlot = index == 0 ? '7:30 AM - 9:00 AM' : (index == 1 ? '12:30 PM - 2:00 PM' : '7:30 PM - 9:00 PM');
                          return _buildMealCard(context, slotName, mealName, timeSlot);
                        },
                      ),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Text('Error loading meal plan'),
                ).animate(delay: 500.ms).fade().slideX(begin: 0.2, curve: AppAnimations.entranceCurve),

                SizedBox(height: AppSpacing.lg),

                // Recent Activity
                SectionHeader(title: 'Recent Activity')
                    .animate(delay: 600.ms).fade().slideX(),
                SizedBox(height: AppSpacing.sm),
                transactionsAsync.when(
                  data: (transactions) {
                    if (transactions.isEmpty) {
                      return Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: const Text('No recent activity.'),
                      );
                    }
                    return Column(
                      children: transactions.take(5).map((tx) {
                        final isExpense = tx.type == entity.TransactionType.expense;
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: context.colorScheme.primaryContainer,
                            child: Icon(
                              isExpense ? Icons.receipt_long : Icons.account_balance_wallet,
                              color: context.colorScheme.primary,
                            ),
                          ),
                          title: Text(tx.title),
                          subtitle: Text(DateFormat('MMM d, h:mm a').format(tx.date)),
                          trailing: Text(
                            '${isExpense ? '-' : '+'}₹${tx.amount.toStringAsFixed(0)}',
                            style: context.textTheme.titleMedium?.copyWith(
                              color: isExpense ? context.colorScheme.error : const Color(0xFF1DB954),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          contentPadding: EdgeInsets.zero,
                        );
                      }).toList(),
                    ).animate(delay: 700.ms).fade().slideY();
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Text('Error loading transactions: $err'),
                ),

                SizedBox(height: AppSpacing.lg),

                // Campus Updates
                SectionHeader(title: 'Campus Updates')
                    .animate(delay: 1000.ms).fade().slideX(),
                SizedBox(height: AppSpacing.sm),
                SizedBox(height: AppSpacing.sm),
                eventsAsync.when(
                  data: (events) {
                    if (events.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: const Text('No recent campus updates.'),
                      );
                    }
                    return SizedBox(
                      height: 150,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: events.length,
                        itemBuilder: (context, index) {
                          final event = events[index];
                          return Container(
                            width: 250,
                            margin: EdgeInsets.only(right: AppSpacing.md),
                            decoration: BoxDecoration(
                              color: context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              border: Border.all(color: context.colorScheme.outlineVariant.withValues(alpha: 0.5)),
                            ),
                            padding: EdgeInsets.all(AppSpacing.md),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: context.colorScheme.primaryContainer,
                                    borderRadius: BorderRadius.circular(AppRadius.sm),
                                  ),
                                  child: Text(
                                    event.category,
                                    style: context.textTheme.labelSmall?.copyWith(
                                      color: context.colorScheme.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                                SizedBox(height: AppSpacing.sm),
                                Text(
                                  event.title,
                                  style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 4),
                                Text(
                                  event.venue,
                                  style: context.textTheme.bodySmall,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Text('Error loading events'),
                ).animate(delay: 1100.ms).fade().slideX(begin: 0.2, curve: AppAnimations.entranceCurve),
                
                SizedBox(height: AppSpacing.xxl),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionChip(BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: context.colorScheme.primaryContainer.withValues(alpha: 0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: context.colorScheme.primary,
              size: 24,
            ),
          ),
          SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: context.textTheme.labelSmall,
          ),
        ],
      ),
    );
  }

  Widget _buildMealCard(BuildContext context, String title, String meal, String time) {
    return Container(
      width: 200,
      margin: EdgeInsets.only(right: AppSpacing.md),
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: context.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: context.colorScheme.outlineVariant.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: context.textTheme.labelMedium?.copyWith(
              color: context.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          Spacer(),
          Text(
            meal,
            style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.access_time, size: 14, color: context.colorScheme.onSurface.withValues(alpha: 0.6)),
              const SizedBox(width: 4),
              Text(
                time,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
