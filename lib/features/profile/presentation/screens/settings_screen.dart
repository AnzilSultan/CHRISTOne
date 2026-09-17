import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/config/theme/theme_provider.dart';
import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/core/constants/app_options.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/core/utils/validators.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:christone/features/profile/domain/services/profile_form_mapper.dart';
import 'package:christone/features/profile/presentation/providers/profile_settings_provider.dart';
import 'package:christone/features/profile/presentation/widgets/budget_edit_dialog.dart';
import 'package:christone/features/profile/presentation/widgets/settings_group_card.dart';
import 'package:christone/features/profile/presentation/widgets/sign_out_dialog.dart';
import 'package:christone/services/firebase/fcm_service.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// App and account preferences. Every control reads from the live profile and
/// writes back through [AuthNotifier.updateProfile].
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: user == null
            ? Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: ShimmerLoading.list(count: 4),
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.xxxl,
                ),
                children: [
                  const _AppearanceSection(),
                  const SizedBox(height: AppSpacing.xl),
                  _BudgetsSection(user: user),
                  const SizedBox(height: AppSpacing.xl),
                  _MealsSection(user: user),
                  const SizedBox(height: AppSpacing.xl),
                  const _NotificationsSection(),
                  const SizedBox(height: AppSpacing.xl),
                  _AccountSection(user: user),
                  const SizedBox(height: AppSpacing.xl),
                  const _AboutSection(),
                ],
              ),
      ),
    );
  }
}

class _AppearanceSection extends ConsumerWidget {
  const _AppearanceSection();

  Future<void> _select(BuildContext context, WidgetRef ref, ThemeMode mode) async {
    final failure = await ref.read(themePreferenceControllerProvider).setThemeMode(mode);
    if (failure != null && context.mounted) {
      AppSnackbar.showError(context, failure.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return SettingsGroupCard(
      title: 'Appearance',
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Theme', style: context.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.md),
              SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text('System'),
                    icon: Icon(Icons.brightness_auto_outlined),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text('Light'),
                    icon: Icon(Icons.light_mode_outlined),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text('Dark'),
                    icon: Icon(Icons.dark_mode_outlined),
                  ),
                ],
                selected: {themeMode},
                showSelectedIcon: false,
                onSelectionChanged: (selection) => _select(context, ref, selection.first),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BudgetsSection extends ConsumerWidget {
  const _BudgetsSection({required this.user});

  final AppUser user;

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref, {
    required String field,
    required String title,
    required String label,
    required FormFieldValidator<String> validator,
    double? initialValue,
    String? helperText,
  }) async {
    final value = await showBudgetEditDialog(
      context,
      title: title,
      label: label,
      validator: validator,
      initialValue: initialValue,
      helperText: helperText,
    );
    if (value == null || !context.mounted) return;

    final failure = await ref.read(authProvider.notifier).updateProfile({field: value});
    if (!context.mounted) return;
    if (failure != null) {
      AppSnackbar.showError(context, failure.message);
    } else {
      AppSnackbar.showSuccess(context, '$title saved');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggestedWeekly = ProfileFormMapper.suggestedWeeklyMealBudget(user.monthlyBudget);

    return SettingsGroupCard(
      title: 'Budgets',
      children: [
        SettingsLinkTile(
          icon: Icons.account_balance_wallet_outlined,
          title: 'Monthly budget',
          subtitle: user.hasMonthlyBudget ? user.monthlyBudget!.asCurrency : 'Not set',
          trailing: const Icon(Icons.edit_outlined, size: 20),
          onTap: () => _edit(
            context,
            ref,
            field: 'monthlyBudget',
            title: 'Monthly budget',
            label: 'Monthly Budget (₹)',
            validator: Validators.budget,
            initialValue: user.monthlyBudget,
          ),
        ),
        SettingsLinkTile(
          icon: Icons.restaurant_outlined,
          title: 'Weekly meal budget',
          subtitle: user.hasWeeklyMealBudget ? user.weeklyMealBudget!.asCurrency : 'Not set',
          trailing: const Icon(Icons.edit_outlined, size: 20),
          onTap: () => _edit(
            context,
            ref,
            field: 'weeklyMealBudget',
            title: 'Weekly meal budget',
            label: 'Weekly Meal Budget (₹)',
            validator: Validators.mealBudget,
            initialValue: user.weeklyMealBudget,
            helperText: suggestedWeekly == null
                ? null
                : 'Suggested: ${suggestedWeekly.asCurrency} (about 40% of your monthly budget)',
          ),
        ),
      ],
    );
  }
}

class _MealsSection extends ConsumerWidget {
  const _MealsSection({required this.user});

  final AppUser user;

  Future<void> _select(BuildContext context, WidgetRef ref, String preference) async {
    if (preference == user.mealPreference) return;
    final failure = await ref.read(authProvider.notifier).updateProfile({
      'mealPreference': preference,
    });
    if (failure != null && context.mounted) {
      AppSnackbar.showError(context, failure.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = user.mealPreference;
    final selected = current != null && AppOptions.mealPreferences.contains(current)
        ? {current}
        : <String>{};

    return SettingsGroupCard(
      title: 'Meals',
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Dietary preference', style: context.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Filters the meal catalogue and planner suggestions.',
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SegmentedButton<String>(
                segments: [
                  for (final option in AppOptions.mealPreferences)
                    ButtonSegment(value: option, label: Text(option)),
                ],
                selected: selected,
                emptySelectionAllowed: true,
                showSelectedIcon: false,
                onSelectionChanged: (selection) {
                  if (selection.isNotEmpty) _select(context, ref, selection.first);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NotificationsSection extends ConsumerWidget {
  const _NotificationsSection();

  Future<void> _save(BuildContext context, WidgetRef ref, NotificationPrefs next) async {
    final failure = await ref.read(notificationPrefsControllerProvider.notifier).save(next);
    if (failure != null && context.mounted) {
      AppSnackbar.showError(context, failure.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(effectiveNotificationPrefsProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider);
    final pushSupported = FcmService.isSupported;

    return SettingsGroupCard(
      title: 'Notifications',
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.notifications_active_outlined),
          title: const Text('Push notifications'),
          subtitle: Text(
            pushSupported ? 'Alerts on this device' : 'Available on Android and iOS',
          ),
          value: pushSupported && prefs.push,
          onChanged: pushSupported
              ? (value) => _save(context, ref, prefs.copyWith(push: value))
              : null,
        ),
        SwitchListTile(
          secondary: const Icon(Icons.account_balance_wallet_outlined),
          title: const Text('Budget alerts'),
          subtitle: const Text('When you near or exceed your monthly budget'),
          value: prefs.budgetAlerts,
          onChanged: (value) => _save(context, ref, prefs.copyWith(budgetAlerts: value)),
        ),
        SwitchListTile(
          secondary: const Icon(Icons.restaurant_outlined),
          title: const Text('Meal reminders'),
          subtitle: const Text('Planner and meal budget nudges'),
          value: prefs.mealReminders,
          onChanged: (value) => _save(context, ref, prefs.copyWith(mealReminders: value)),
        ),
        SwitchListTile(
          secondary: const Icon(Icons.school_outlined),
          title: const Text('Campus updates'),
          subtitle: const Text('Projects, events and application status'),
          value: prefs.campusUpdates,
          onChanged: (value) => _save(context, ref, prefs.copyWith(campusUpdates: value)),
        ),
        SettingsLinkTile(
          icon: Icons.inbox_outlined,
          title: 'Notification inbox',
          subtitle: unreadCount > 0 ? '$unreadCount unread' : 'All caught up',
          onTap: () => context.pushNamed(RouteNames.notifications),
        ),
      ],
    );
  }
}

class _AccountSection extends ConsumerWidget {
  const _AccountSection({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsGroupCard(
      title: 'Account',
      children: [
        SettingsLinkTile(
          icon: Icons.alternate_email_rounded,
          title: 'Signed in as',
          subtitle: user.email,
        ),
        SettingsLinkTile(
          icon: Icons.person_outline_rounded,
          title: 'Edit profile',
          onTap: () => context.pushNamed(RouteNames.editProfile),
        ),
        SettingsLinkTile(
          icon: Icons.logout_rounded,
          title: 'Sign out',
          destructive: true,
          trailing: const SizedBox.shrink(),
          onTap: () => confirmSignOut(context, ref),
        ),
      ],
    );
  }
}

class _AboutSection extends StatelessWidget {
  const _AboutSection();

  @override
  Widget build(BuildContext context) {
    return const SettingsGroupCard(
      title: 'About',
      children: [
        SettingsLinkTile(
          icon: Icons.info_outline_rounded,
          title: AppConstants.appName,
          subtitle: AppConstants.appTagline,
        ),
        SettingsLinkTile(
          icon: Icons.groups_outlined,
          title: 'Built by',
          subtitle: '${AppConstants.universityName} - Team A Cube',
        ),
      ],
    );
  }
}
