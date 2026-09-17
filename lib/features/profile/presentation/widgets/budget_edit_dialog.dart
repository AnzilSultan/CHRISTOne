import 'package:christone/features/profile/domain/services/profile_form_mapper.dart';
import 'package:christone/shared/widgets/inputs/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Asks for a rupee amount with validation. Resolves to the parsed amount, or
/// null when the user cancels.
Future<double?> showBudgetEditDialog(
  BuildContext context, {
  required String title,
  required String label,
  required FormFieldValidator<String> validator,
  double? initialValue,
  String? helperText,
}) {
  return showDialog<double>(
    context: context,
    builder: (_) => _BudgetEditDialog(
      title: title,
      label: label,
      validator: validator,
      initialValue: initialValue,
      helperText: helperText,
    ),
  );
}

class _BudgetEditDialog extends StatefulWidget {
  const _BudgetEditDialog({
    required this.title,
    required this.label,
    required this.validator,
    this.initialValue,
    this.helperText,
  });

  final String title;
  final String label;
  final FormFieldValidator<String> validator;
  final double? initialValue;
  final String? helperText;

  @override
  State<_BudgetEditDialog> createState() => _BudgetEditDialogState();
}

class _BudgetEditDialogState extends State<_BudgetEditDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: ProfileFormMapper.amountText(widget.initialValue),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final value = ProfileFormMapper.parseAmount(_controller.text);
    if (value == null) return;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: AppTextField(
          controller: _controller,
          label: widget.label,
          helperText: widget.helperText,
          keyboardType: const TextInputType.numberWithOptions(decimal: false),
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: widget.validator,
          prefixIcon: Icons.currency_rupee_rounded,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
