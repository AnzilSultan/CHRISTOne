import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';

import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/config/theme/app_animations.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/config/router/route_names.dart';
import 'package:christone/shared/widgets/avatars/user_avatar.dart';
import 'package:christone/shared/widgets/cards/info_card.dart';
import 'package:christone/shared/widgets/buttons/secondary_button.dart';

import 'package:christone/features/auth/presentation/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            // Avatar & Basic Info
            Center(
              child: Column(
                children: [
                  UserAvatar(
                    imageUrl: user?.photoUrl,
                    name: user?.displayName ?? 'Student',
                    size: 80,
                  ),
                  SizedBox(height: AppSpacing.md),
                  Text(
                    user?.displayName ?? 'Student',
                    style: context.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: AppSpacing.xs),
                  Text(
                    user?.email ?? 'student@christuniversity.in',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: context.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: context.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Computer Science • Semester 5', // Hardcoded for now
                      style: context.textTheme.labelMedium?.copyWith(
                        color: context.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ).animate().fade(duration: AppAnimations.normal).scale(curve: AppAnimations.entranceCurve),

            SizedBox(height: AppSpacing.xl),

            // Info Cards Row
            Row(
              children: [
                Expanded(
                  child: InfoCard(
                    title: 'Monthly Budget',
                    value: '₹10,000',
                    icon: Icons.account_balance_wallet,
                  ),
                ),
                SizedBox(width: AppSpacing.md),
                Expanded(
                  child: InfoCard(
                    title: 'Register No',
                    value: '22112233',
                    icon: Icons.badge,
                  ),
                ),
              ],
            ).animate(delay: 100.ms).fade().slideY(begin: 0.1),

            SizedBox(height: AppSpacing.lg),

            // Settings Menu
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: context.colorScheme.outlineVariant.withValues(alpha: 0.5)),
              ),
              child: Column(
                children: [
                  _buildMenuTile(
                    context,
                    icon: Icons.person_outline,
                    title: 'Edit Profile',
                    onTap: () => context.pushNamed(RouteNames.editProfile),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildMenuTile(
                    context,
                    icon: Icons.notifications_outlined,
                    title: 'Notifications',
                    onTap: () => context.pushNamed(RouteNames.notifications),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildMenuTile(
                    context,
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    onTap: () => context.pushNamed(RouteNames.settings),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildMenuTile(
                    context,
                    icon: Icons.help_outline,
                    title: 'Help & Support',
                    onTap: () {},
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildMenuTile(
                    context,
                    icon: Icons.info_outline,
                    title: 'About',
                    onTap: () {},
                  ),
                ],
              ),
            ).animate(delay: 200.ms).fade().slideY(begin: 0.1),

            SizedBox(height: AppSpacing.xl),

            // Sign Out Button
            SecondaryButton(
              text: 'Sign Out',
              onPressed: () {
                ref.read(authProvider.notifier).signOut();
              },
              icon: Icons.logout,
              isFullWidth: true,
              
            ).animate(delay: 300.ms).fade().slideY(begin: 0.1),
            
            SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile(BuildContext context, {required IconData icon, required String title, required VoidCallback onTap}) {
    return ListTile(
      leading: Icon(icon, color: context.colorScheme.primary),
      title: Text(title, style: context.textTheme.titleMedium),
      trailing: Icon(Icons.chevron_right, color: context.colorScheme.onSurface.withValues(alpha: 0.4)),
      onTap: onTap,
    );
  }
}
