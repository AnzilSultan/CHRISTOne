import 'package:christone/core/extensions/context_extensions.dart';
import 'package:flutter/material.dart';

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
    // Guard against a stored value that is not in the option list, which would
    // otherwise throw inside DropdownButton.
    final hasValue = value != null && items.any((i) => i.value == value);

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
          key: ValueKey<T?>(hasValue ? value : null),
          initialValue: hasValue ? value : null,
          items: items,
          onChanged: onChanged,
          validator: validator,
          isExpanded: true,
          decoration: InputDecoration(hintText: hint),
          icon: Icon(
            Icons.expand_more,
            color: context.colorScheme.onSurfaceVariant,
          ),
          dropdownColor: context.colorScheme.surfaceContainerLow,
          style: context.textTheme.bodyLarge?.copyWith(
            color: context.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
