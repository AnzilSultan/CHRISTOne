import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:flutter/material.dart';

/// Brand-coloured hero card (budget summary, planner summary). Text and icons
/// inside default to white for contrast against the green gradient.
class GradientCard extends StatelessWidget {
  final Widget child;
  final Gradient? gradient;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  const GradientCard({
    super.key,
    required this.child,
    this.gradient,
    this.padding,
    this.borderRadius,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveRadius = borderRadius ?? BorderRadius.circular(AppRadius.lg);
    const foreground = Colors.white;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: effectiveRadius,
        child: Ink(
          decoration: BoxDecoration(
            gradient: gradient ?? context.appColors.cardGradient,
            borderRadius: effectiveRadius,
            boxShadow: [
              BoxShadow(
                color: context.colorScheme.primary.withValues(alpha: 0.25),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
            child: Theme(
              data: Theme.of(context).copyWith(
                textTheme: context.textTheme.apply(
                  bodyColor: foreground,
                  displayColor: foreground,
                ),
                iconTheme: const IconThemeData(color: foreground),
              ),
              child: DefaultTextStyle(
                style: context.textTheme.bodyMedium!.copyWith(color: foreground),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
