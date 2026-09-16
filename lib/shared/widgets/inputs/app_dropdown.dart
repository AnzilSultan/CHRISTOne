import 'package:flutter/material.dart';
import 'package:christone/core/extensions/context_extensions.dart';

class AppDropdown<T> extends StatelessWidget {
  final String label;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final T? value;
  final String? hint;
  final FormFieldValidator<T>? validator;

  const AppDropdown({
    super.key,
    required this.label,
    required this.items,
    this.onChanged,
    this.value,
    this.hint,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: context.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          initialValue: value,
          items: items,
          onChanged: onChanged,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: onChanged != null
                ? context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3)
                : context.colorScheme.surfaceContainerHighest.withValues(alpha: 0.1),
          ),
          icon: Icon(
            Icons.expand_more,
            color: context.colorScheme.onSurfaceVariant,
          ),
          dropdownColor: context.colorScheme.surface,
          style: context.textTheme.bodyLarge?.copyWith(
            color: context.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
