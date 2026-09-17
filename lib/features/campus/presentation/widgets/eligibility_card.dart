import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:flutter/material.dart';

/// Shows a project's eligibility criteria and whether the signed-in student
/// meets them.
class EligibilityCard extends StatelessWidget {
  final Eligibility eligibility;
  final AppUser? user;

  const EligibilityCard({
    super.key,
    required this.eligibility,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    final result =
        user == null
            ? null
            : eligibility.evaluate(
              yearOfStudy: user!.yearOfStudy,
              department: user!.department,
            );
    final Color accent;
    final IconData icon;
    final String verdict;
    if (result == null) {
      accent = context.appColors.info;
      icon = Icons.info_outline_rounded;
      verdict = 'Sign in to check your eligibility.';
    } else if (result.isEligible) {
      accent = context.appColors.success;
      icon = Icons.verified_rounded;
      verdict = 'You are eligible to apply.';
    } else {
      accent = context.appColors.warning;
      icon = Icons.block_rounded;
      verdict = result.reason ?? 'You are not eligible for this project.';
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: context.isDarkMode ? 0.18 : 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: accent, size: 22),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  verdict,
                  style: context.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            eligibility.summary,
            style: context.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (eligibility.description.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              eligibility.description,
              style: context.textTheme.bodySmall?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
