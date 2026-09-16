import 'package:flutter/material.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/core/extensions/context_extensions.dart';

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

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: effectiveRadius,
        child: Container(
          decoration: BoxDecoration(
            gradient: gradient,
            color: gradient == null ? context.colorScheme.primary : null,
            borderRadius: effectiveRadius,
            boxShadow: [
              BoxShadow(
                color: context.colorScheme.primary.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
            child: Theme(
              data: Theme.of(context).copyWith(
                textTheme: context.textTheme.apply(
                  bodyColor: context.colorScheme.onPrimary,
                  displayColor: context.colorScheme.onPrimary,
                ),
                iconTheme: IconThemeData(color: context.colorScheme.onPrimary),
              ),
              child: DefaultTextStyle(
                style: TextStyle(color: context.colorScheme.onPrimary),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
