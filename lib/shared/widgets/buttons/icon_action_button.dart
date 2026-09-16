import 'package:flutter/material.dart';
import 'package:christone/core/extensions/context_extensions.dart';

class IconActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? iconColor;
  final double size;
  final String? tooltip;

  const IconActionButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.backgroundColor,
    this.iconColor,
    this.size = 40.0,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: IconButton.filledTonal(
        icon: Icon(icon, color: iconColor),
        onPressed: onPressed,
        tooltip: tooltip,
        style: IconButton.styleFrom(
          backgroundColor: backgroundColor ?? context.colorScheme.secondaryContainer,
          foregroundColor: iconColor ?? context.colorScheme.onSecondaryContainer,
          padding: EdgeInsets.zero,
        ),
      ),
    );
  }
}
