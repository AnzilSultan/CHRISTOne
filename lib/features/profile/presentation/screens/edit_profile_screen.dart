import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/constants/app_options.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/core/utils/validators.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/profile/domain/services/profile_form_mapper.dart';
import 'package:christone/shared/widgets/avatars/user_avatar.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/inputs/app_dropdown.dart';
import 'package:christone/shared/widgets/inputs/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Edits every onboarding field. Only the fields that changed are written.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _preferredNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _registerNoController = TextEditingController();
  final _budgetController = TextEditingController();
  final _mealBudgetController = TextEditingController();

  String? _department;
  int? _yearOfStudy;
  String? _campus;
  String? _residentType;
  String? _mealPreference;

  bool _prefilled = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _budgetController.addListener(_onBudgetChanged);
    final user = ref.read(currentUserProvider);
    if (user != null) _prefill(user);
  }

  @override
  void dispose() {
    _budgetController.removeListener(_onBudgetChanged);
    _fullNameController.dispose();
    _preferredNameController.dispose();
    _phoneController.dispose();
    _registerNoController.dispose();
    _budgetController.dispose();
    _mealBudgetController.dispose();
    super.dispose();
  }

  void _onBudgetChanged() {
    if (mounted) setState(() {});
  }

  void _prefill(AppUser user) {
    final values = ProfileFormValues.fromUser(user);
    _fullNameController.text = values.fullName;
    _preferredNameController.text = values.preferredName;
    _phoneController.text = values.phone;
    _registerNoController.text = values.registerNumber;
    _budgetController.text = values.monthlyBudget;
    _mealBudgetController.text = values.weeklyMealBudget;
    _department = values.department;
    _yearOfStudy = values.yearOfStudy;
    _campus = values.campus;
    _residentType = values.residentType;
    _mealPreference = values.mealPreference;
    _prefilled = true;
  }

  ProfileFormValues get _formValues => ProfileFormValues(
        fullName: _fullNameController.text,
        preferredName: _preferredNameController.text,
        phone: _phoneController.text,
        registerNumber: _registerNoController.text,
        department: _department,
        yearOfStudy: _yearOfStudy,
        campus: _campus,
        residentType: _residentType,
        mealPreference: _mealPreference,
        monthlyBudget: _budgetController.text,
        weeklyMealBudget: _mealBudgetController.text,
      );

  double? get _suggestedWeeklyMealBudget => ProfileFormMapper.suggestedWeeklyMealBudget(
        ProfileFormMapper.parseAmount(_budgetController.text),
      );

  Future<void> _save() async {
    context.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final current = ref.read(currentUserProvider);
    if (current == null) {
      AppSnackbar.showError(context, 'Please sign in again to continue.');
      return;
    }

    final fields = ProfileFormMapper.changedFields(current, _formValues);
    if (fields.isEmpty) {
      AppSnackbar.show(context, 'No changes to save.');
      return;
    }

    setState(() => _isSaving = true);
    final failure = await ref.read(authProvider.notifier).updateProfile(fields);
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (failure != null) {
      AppSnackbar.showError(context, failure.message);
      return;
    }
    AppSnackbar.showSuccess(context, 'Profile updated');
    if (Navigator.of(context).canPop()) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AppUser?>(currentUserProvider, (_, user) {
      if (user != null && !_prefilled) setState(() => _prefill(user));
    });
    final user = ref.watch(currentUserProvider);
    final suggested = _suggestedWeeklyMealBudget;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: user == null || !_prefilled
            ? Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: ShimmerLoading.detail(),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.lg,
                  AppSpacing.xl,
                  AppSpacing.xxxl,
                ),
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: UserAvatar(
                          imageUrl: user.photoUrl,
                          name: user.nameOrEmail,
                          size: 88,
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
                        prefixIcon: Icons.person_outline_rounded,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppTextField(
                        controller: _preferredNameController,
                        label: 'Preferred Name',
                        hint: 'What should we call you?',
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        prefixIcon: Icons.waving_hand_outlined,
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
                        prefixIcon: Icons.phone_outlined,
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
                        prefixIcon: Icons.badge_outlined,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppDropdown<String>(
                        value: _department,
                        label: 'Department',
                        hint: 'Select department',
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
                                onPressed: () =>
                                    _mealBudgetController.text = suggested.toStringAsFixed(0),
                                child: const Text('Use'),
                              ),
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _isSaving ? null : _save(),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppDropdown<String>(
                        value: _mealPreference,
                        label: 'Dietary Preference',
                        hint: 'Select',
                        items: AppOptions.mealPreferences
                            .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                            .toList(),
                        onChanged: (val) => setState(() => _mealPreference = val),
                      ),
                      const SizedBox(height: AppSpacing.xxxl),
                      PrimaryButton(
                        text: 'Save Changes',
                        isLoading: _isSaving,
                        onPressed: _isSaving ? null : _save,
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
