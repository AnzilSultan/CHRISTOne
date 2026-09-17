import 'package:christone/config/theme/app_radius.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:flutter/material.dart';

/// Flat outlined container shared by the Home sections so lists of rows read
/// as one card rather than a stack of elevated tiles.
class HomeCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  const HomeCard({super.key, required this.child, this.onTap, this.padding});

  @override
  Widget build(BuildContext context) {
    final body = padding == null ? child : Padding(padding: padding!, child: child);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: context.colorScheme.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: context.colorScheme.outlineVariant),
      ),
      child: onTap == null ? body : InkWell(onTap: onTap, child: body),
    );
  }
}

/// Muted one-line note used under a heading when one half of a section has
/// nothing to show while the other half does.
class HomeInlineNote extends StatelessWidget {
  final String text;

  const HomeInlineNote(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: context.textTheme.bodySmall?.copyWith(color: context.colorScheme.onSurfaceVariant),
    );
  }
}
