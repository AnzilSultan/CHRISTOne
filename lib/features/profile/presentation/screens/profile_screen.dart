import 'package:christone/config/router/route_names.dart';
import 'package:christone/config/theme/app_animations.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/core/utils/validators.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:christone/features/profile/domain/services/profile_form_mapper.dart';
import 'package:christone/features/profile/presentation/widgets/budget_edit_dialog.dart';
import 'package:christone/features/profile/presentation/widgets/settings_group_card.dart';
import 'package:christone/features/profile/presentation/widgets/sign_out_dialog.dart';
import 'package:christone/shared/widgets/avatars/user_avatar.dart';
import 'package:christone/shared/widgets/buttons/secondary_button.dart';
import 'package:christone/shared/widgets/cards/info_card.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The student's profile, reached from the Home avatar.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const String _myApplicationsPath = '/campus/my-applications';
  static const String _myRegistrationsPath = '/campus/my-registrations';
  static const String _savingsGoalsPath = '/dashboard/savings';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.pushNamed(RouteNames.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: user == null
            ? Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: ShimmerLoading.detail(),
              )
            : _ProfileBody(user: user),
      ),
    );
  }
}

class _ProfileBody extends ConsumerWidget {
  const _ProfileBody({required this.user});

  final AppUser user;

  Future<void> _editBudget(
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
    final unreadCount = ref.watch(unreadNotificationCountProvider);
    final suggestedWeekly = ProfileFormMapper.suggestedWeeklyMealBudget(user.monthlyBudget);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xxxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ProfileHeader(user: user)
              .animate()
              .fade(duration: AppAnimations.normal)
              .scale(begin: const Offset(0.96, 0.96), curve: AppAnimations.entranceCurve),
          const SizedBox(height: AppSpacing.xl),
          InfoCard(
            title: 'Monthly Budget',
            value: user.hasMonthlyBudget ? user.monthlyBudget!.asCurrency : 'Not set',
            subtitle: user.hasMonthlyBudget ? 'Tap to change' : 'Tap to set a monthly limit',
            icon: Icons.account_balance_wallet_outlined,
            onTap: () => _editBudget(
              context,
              ref,
              field: 'monthlyBudget',
              title: 'Monthly budget',
              label: 'Monthly Budget (₹)',
              validator: Validators.budget,
              initialValue: user.monthlyBudget,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          InfoCard(
            title: 'Weekly Meal Budget',
            value: user.hasWeeklyMealBudget ? user.weeklyMealBudget!.asCurrency : 'Not set',
            subtitle: user.hasWeeklyMealBudget ? 'Tap to change' : 'Tap to set a weekly food limit',
            icon: Icons.restaurant_outlined,
            iconColor: context.appColors.warning,
            onTap: () => _editBudget(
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
          ).animate(delay: 80.ms).fade().slideY(begin: 0.08),
          const SizedBox(height: AppSpacing.xl),
          SettingsGroupCard(
            title: 'Details',
            children: [
              SettingsLinkTile(
                icon: Icons.badge_outlined,
                title: 'Register number',
                subtitle: _orNotSet(user.registerNumber),
              ),
              SettingsLinkTile(
                icon: Icons.phone_outlined,
                title: 'Phone',
                subtitle: _orNotSet(user.phoneNumber),
              ),
              SettingsLinkTile(
                icon: Icons.alternate_email_rounded,
                title: 'Email',
                subtitle: user.email,
              ),
            ],
          ).animate(delay: 140.ms).fade().slideY(begin: 0.08),
          const SizedBox(height: AppSpacing.xl),
          SettingsGroupCard(
            title: 'Quick links',
            children: [
              SettingsLinkTile(
                icon: Icons.person_outline_rounded,
                title: 'Edit profile',
                onTap: () => context.pushNamed(RouteNames.editProfile),
              ),
              SettingsLinkTile(
                icon: Icons.settings_outlined,
                title: 'Settings',
                onTap: () => context.pushNamed(RouteNames.settings),
              ),
              SettingsLinkTile(
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                trailing: _UnreadTrailing(count: unreadCount),
                onTap: () => context.pushNamed(RouteNames.notifications),
              ),
              SettingsLinkTile(
                icon: Icons.work_outline_rounded,
                title: 'My applications',
                onTap: () => context.go(ProfileScreen._myApplicationsPath),
              ),
              SettingsLinkTile(
                icon: Icons.event_available_outlined,
                title: 'My registrations',
                onTap: () => context.go(ProfileScreen._myRegistrationsPath),
              ),
              SettingsLinkTile(
                icon: Icons.savings_outlined,
                title: 'Savings goals',
                onTap: () => context.go(ProfileScreen._savingsGoalsPath),
              ),
            ],
          ).animate(delay: 200.ms).fade().slideY(begin: 0.08),
          const SizedBox(height: AppSpacing.xxl),
          SecondaryButton(
            text: 'Sign out',
            icon: Icons.logout_rounded,
            onPressed: () => confirmSignOut(context, ref),
          ),
        ],
      ),
    );
  }

  static String _orNotSet(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? 'Not set' : trimmed;
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final preferred = user.preferredName?.trim() ?? '';
    final chips = <_ChipData>[
      if (user.academicSummary != null)
        _ChipData(Icons.school_outlined, user.academicSummary!),
      if (user.campus != null) _ChipData(Icons.location_on_outlined, user.campus!),
      if (user.residentType != null) _ChipData(Icons.home_outlined, user.residentType!),
      if (user.mealPreference != null)
        _ChipData(
          user.isVegetarian ? Icons.eco_outlined : Icons.restaurant_menu_outlined,
          user.mealPreference!,
        ),
    ];

    return Column(
      children: [
        UserAvatar(imageUrl: user.photoUrl, name: user.nameOrEmail, size: 88),
        const SizedBox(height: AppSpacing.md),
        Text(
          user.nameOrEmail,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (preferred.isNotEmpty && preferred != user.displayName.trim()) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Goes by $preferred',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.primary),
          ),
        ],
        const SizedBox(height: AppSpacing.xs),
        Text(
          user.email,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.textTheme.bodyMedium?.copyWith(color: context.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.md),
        if (chips.isEmpty)
          TextButton.icon(
            onPressed: () => context.pushNamed(RouteNames.editProfile),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Add your academic details'),
          )
        else
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final chip in chips)
                Chip(
                  avatar: Icon(chip.icon, size: 16, color: context.colorScheme.onSecondaryContainer),
                  label: Text(chip.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                  backgroundColor: context.colorScheme.secondaryContainer,
                  labelStyle: context.textTheme.labelMedium?.copyWith(
                    color: context.colorScheme.onSecondaryContainer,
                  ),
                  side: BorderSide.none,
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
      ],
    );
  }
}

class _ChipData {
  const _ChipData(this.icon, this.label);

  final IconData icon;
  final String label;
}

class _UnreadTrailing extends StatelessWidget {
  const _UnreadTrailing({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (count > 0)
          Badge.count(
            count: count,
            backgroundColor: context.colorScheme.error,
            textColor: context.colorScheme.onError,
          ),
        const SizedBox(width: AppSpacing.sm),
        Icon(Icons.chevron_right_rounded, color: context.colorScheme.onSurfaceVariant),
      ],
    );
  }
}
