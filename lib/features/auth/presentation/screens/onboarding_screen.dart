import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/core/constants/app_options.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/core/utils/validators.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:christone/shared/widgets/inputs/app_dropdown.dart';
import 'package:christone/shared/widgets/inputs/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One-time profile setup for a new account. Everything captured here is
/// editable later from Profile and Settings.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _fullNameController;
  final _preferredNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _registerNoController = TextEditingController();
  final _budgetController = TextEditingController();
  final _mealBudgetController = TextEditingController();

  String? _department;
  int? _yearOfStudy;
  String? _campus;
  String? _mealPreference;
  String? _residentType;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    _fullNameController = TextEditingController(text: user?.displayName ?? '');
    _budgetController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _preferredNameController.dispose();
    _phoneController.dispose();
    _registerNoController.dispose();
    _budgetController.dispose();
    _mealBudgetController.dispose();
    super.dispose();
  }

  double? get _suggestedWeeklyMealBudget {
    final monthly = double.tryParse(_budgetController.text.trim());
    if (monthly == null || monthly <= 0) return null;
    final weekly = monthly * AppConstants.suggestedFoodShare / AppConstants.weeksPerMonth;
    return (weekly / 50).round() * 50.0;
  }

  Future<void> _submit() async {
    context.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSaving = true);
    final fields = <String, dynamic>{
      'displayName': _fullNameController.text.trim(),
      'preferredName': _preferredNameController.text.trim(),
      'phoneNumber': _phoneController.text.trim(),
      'registerNumber': _registerNoController.text.trim(),
      'department': _department,
      'yearOfStudy': _yearOfStudy,
      'campus': _campus,
      'residentType': _residentType,
      'mealPreference': _mealPreference,
      'monthlyBudget': double.parse(_budgetController.text.trim()),
      'weeklyMealBudget': double.parse(_mealBudgetController.text.trim()),
    };

    final failure = await ref.read(authProvider.notifier).completeOnboarding(fields);
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (failure != null) {
      AppSnackbar.showError(context, failure.message);
    }
    // On success the live profile stream flips isOnboarded and the router
    // redirects to Home automatically.
  }

  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You can finish setting up your profile the next time you sign in.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign out')),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(authProvider.notifier).signOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final suggested = _suggestedWeeklyMealBudget;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete your profile'),
        automaticallyImplyLeading: false,
        actions: [
          TextButton.icon(
            onPressed: _isSaving ? null : _signOut,
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text('Sign out'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.xxxl),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome to CHRISTOne!',
                  style: context.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Tell us a little about yourself so we can personalise meals, campus opportunities and your budget.',
                  style: context.textTheme.bodyLarge?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                const _SectionLabel('About you'),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _fullNameController,
                  label: 'Full Name',
                  hint: 'As on your ID card',
                  validator: Validators.name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  controller: _preferredNameController,
                  label: 'Preferred Name',
                  hint: 'What should we call you?',
                  validator: Validators.required('Preferred name is required'),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  controller: _phoneController,
                  label: 'Phone Number',
                  hint: '10-digit mobile number',
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+]'))],
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.xxl),
                const _SectionLabel('Academics'),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _registerNoController,
                  label: 'Register Number',
                  hint: 'e.g. 2262045',
                  validator: Validators.registerNumber,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppDropdown<String>(
                  value: _department,
                  label: 'Department',
                  hint: 'Select department',
                  validator: Validators.requiredChoice('Select your department'),
                  items: AppOptions.departments
                      .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                      .toList(),
                  onChanged: (val) => setState(() => _department = val),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppDropdown<int>(
                        value: _yearOfStudy,
                        label: 'Year of Study',
                        hint: 'Year',
                        validator: Validators.requiredChoice('Required'),
                        items: AppOptions.yearsOfStudy
                            .map((y) => DropdownMenuItem(value: y, child: Text('Year $y')))
                            .toList(),
                        onChanged: (val) => setState(() => _yearOfStudy = val),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppDropdown<String>(
                        value: _residentType,
                        label: 'Residence',
                        hint: 'Select',
                        validator: Validators.requiredChoice('Required'),
                        items: AppOptions.residentTypes
                            .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                            .toList(),
                        onChanged: (val) => setState(() => _residentType = val),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                AppDropdown<String>(
                  value: _campus,
                  label: 'Campus',
                  hint: 'Select campus',
                  validator: Validators.requiredChoice('Select your campus'),
                  items: AppOptions.campuses
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) => setState(() => _campus = val),
                ),
                const SizedBox(height: AppSpacing.xxl),
                const _SectionLabel('Money & meals'),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  controller: _budgetController,
                  label: 'Monthly Budget (₹)',
                  hint: 'How much do you plan to spend each month?',
                  keyboardType: const TextInputType.numberWithOptions(decimal: false),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: Validators.budget,
                  prefixIcon: Icons.account_balance_wallet_outlined,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  controller: _mealBudgetController,
                  label: 'Weekly Meal Budget (₹)',
                  hint: 'Spending limit for campus food per week',
                  helperText: suggested == null
                      ? 'Used for meal recommendations and planning'
                      : 'Suggested: ${suggested.asCurrency} (about 40% of your monthly budget)',
                  keyboardType: const TextInputType.numberWithOptions(decimal: false),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: Validators.mealBudget,
                  prefixIcon: Icons.restaurant_outlined,
                  suffixIcon: suggested == null
                      ? null
                      : TextButton(
                          onPressed: () => _mealBudgetController.text = suggested.toStringAsFixed(0),
                          child: const Text('Use'),
                        ),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppDropdown<String>(
                  value: _mealPreference,
                  label: 'Dietary Preference',
                  hint: 'Select',
                  validator: Validators.requiredChoice('Select your dietary preference'),
                  items: AppOptions.mealPreferences
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (val) => setState(() => _mealPreference = val),
                ),
                const SizedBox(height: AppSpacing.xxxl),
                PrimaryButton(
                  text: 'Complete Setup',
                  isLoading: _isSaving,
                  onPressed: _isSaving ? null : _submit,
                  icon: Icons.check_rounded,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: context.textTheme.labelMedium?.copyWith(
        color: context.colorScheme.primary,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
      ),
    );
  }
}
