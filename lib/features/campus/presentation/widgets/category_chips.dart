import 'package:christone/config/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// Horizontal single-select filter row with a leading "All" chip.
class CategoryChips<T> extends StatelessWidget {
  final List<T> items;
  final String Function(T item) label;
  final T? selected;
  final ValueChanged<T?> onSelected;

  const CategoryChips({
    super.key,
    required this.items,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: AppSpacing.paddingHorizontalMd,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.sm),
            child: FilterChip(
              label: const Text('All'),
              selected: selected == null,
              onSelected: (_) => onSelected(null),
            ),
          ),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: FilterChip(
                label: Text(label(item)),
                selected: selected == item,
                onSelected:
                    (isSelected) => onSelected(isSelected ? item : null),
              ),
            ),
        ],
      ),
    );
  }
}
