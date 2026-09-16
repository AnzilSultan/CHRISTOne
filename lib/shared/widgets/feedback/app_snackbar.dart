import 'package:flutter/material.dart';
import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';

class AppSnackbar {
  static void show(BuildContext context, String message) {
    _showSnackBar(
      context,
      message,
      icon: Icons.info_outline,
      backgroundColor: context.colorScheme.inverseSurface,
      textColor: context.colorScheme.onInverseSurface,
    );
  }

  static void showError(BuildContext context, String message) {
    _showSnackBar(
      context,
      message,
      icon: Icons.error_outline,
      backgroundColor: context.colorScheme.error,
      textColor: context.colorScheme.onError,
    );
  }

  static void showSuccess(BuildContext context, String message) {
    // We use a green shade or tertiary color depending on theme, defaulting to standard green success
    final bgColor = context.colorScheme.tertiary;
    final fgColor = context.colorScheme.onTertiary;
    
    _showSnackBar(
      context,
      message,
      icon: Icons.check_circle_outline,
      backgroundColor: bgColor,
      textColor: fgColor,
    );
  }

  static void _showSnackBar(
    BuildContext context,
    String message, {
    required IconData icon,
    required Color backgroundColor,
    required Color textColor,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: textColor, size: 24),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  message,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: backgroundColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
  }
}
