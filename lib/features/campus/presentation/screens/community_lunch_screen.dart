import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/shared/widgets/cards/gradient_card.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';

class CommunityLunchScreen extends ConsumerStatefulWidget {
  const CommunityLunchScreen({super.key});

  @override
  ConsumerState<CommunityLunchScreen> createState() => _CommunityLunchScreenState();
}

class _CommunityLunchScreenState extends ConsumerState<CommunityLunchScreen> {
  bool _hasClaimedPass = false;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Lunch'),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.edgeInsetsAllNormal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Card
            GradientCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.people_alt_rounded, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: AppSpacing.normal),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'CHRIST Community Lunch',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              'Fellowship & Dining Initiative',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.normal),
                  const Text(
                    'The CHRIST Community Lunch is a university-wide fellowship gathering where students, faculty, and research scholars share wholesome meals together to foster unity, equality, and campus community spirit.',
                    style: TextStyle(color: Colors.white, fontSize: 14, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.large),

            // Schedule Section
            Text(
              'Schedule & Timings',
              style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.small),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                side: BorderSide(color: context.colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    _buildInfoRow(
                      context,
                      Icons.calendar_month,
                      'Days & Frequency',
                      'Every Wednesday & 1st Friday of every month',
                    ),
                    const Divider(height: 24),
                    _buildInfoRow(
                      context,
                      Icons.access_time,
                      'Service Timing',
                      '12:30 PM – 1:45 PM (During common lunch break)',
                    ),
                    const Divider(height: 24),
                    _buildInfoRow(
                      context,
                      Icons.location_on_outlined,
                      'Participating Venues',
                      'Central Dining Hall (Block II), Main Quadrangle Dining, and Kengeri Mess Hall',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.large),

            // Eligibility Section
            Text(
              'Eligibility & Guidelines',
              style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.small),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                side: BorderSide(color: context.colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: [
                    _buildGuidelineItem(
                      context,
                      Icons.school,
                      'Student Eligibility',
                      'Open to all currently enrolled Under-Graduate, Post-Graduate, and Ph.D. scholars with valid Student ID card.',
                    ),
                    const SizedBox(height: AppSpacing.normal),
                    _buildGuidelineItem(
                      context,
                      Icons.badge,
                      'Faculty & Staff',
                      'All university faculty members, non-teaching staff, and administrative teams are welcome.',
                    ),
                    const SizedBox(height: AppSpacing.normal),
                    _buildGuidelineItem(
                      context,
                      Icons.eco,
                      'Zero Waste Policy',
                      'Community lunch follows a strict Zero Food Wastage pledge. Take only what you finish.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.large),

            // Lunch Pass Claim Card
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: _hasClaimedPass
                    ? context.appColors.success.withValues(alpha: 0.1)
                    : context.colorScheme.primaryContainer.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                  color: _hasClaimedPass ? context.appColors.success : context.colorScheme.primary,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        _hasClaimedPass ? Icons.check_circle : Icons.qr_code_scanner,
                        color: _hasClaimedPass ? context.appColors.success : context.colorScheme.primary,
                        size: 32,
                      ),
                      const SizedBox(width: AppSpacing.normal),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _hasClaimedPass ? 'Lunch Pass Active' : 'Upcoming Community Lunch Pass',
                              style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              _hasClaimedPass
                                  ? 'Token: CHRIST-CL-${user?.uid.substring(0, 6).toUpperCase() ?? "PASS"}'
                                  : 'Claim your token for this Wednesday\'s community fellowship lunch.',
                              style: context.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (_hasClaimedPass)
                        const StatusBadge(label: 'CONFIRMED', status: BadgeStatus.accepted),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    text: _hasClaimedPass ? 'Pass Claimed & Verified' : 'Claim Community Lunch Pass',
                    onPressed: _hasClaimedPass
                        ? null
                        : () {
                            setState(() => _hasClaimedPass = true);
                            AppSnackbar.showSuccess(
                              context,
                              'Community Lunch pass successfully claimed for this Wednesday!',
                            );
                          },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String title, String subtitle) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: context.colorScheme.primary, size: 22),
        const SizedBox(width: AppSpacing.normal),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.textTheme.labelMedium?.copyWith(color: context.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 2),
              Text(subtitle, style: context.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGuidelineItem(BuildContext context, IconData icon, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: context.colorScheme.primary.withValues(alpha: 0.1),
          child: Icon(icon, size: 16, color: context.colorScheme.primary),
        ),
        const SizedBox(width: AppSpacing.normal),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(description, style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ],
    );
  }
}
