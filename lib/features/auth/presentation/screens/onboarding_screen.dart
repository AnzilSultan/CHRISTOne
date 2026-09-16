import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:christone/config/router/route_names.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/auth/data/models/user_model.dart';
import 'package:christone/shared/widgets/inputs/app_text_field.dart';
import 'package:christone/shared/widgets/inputs/app_dropdown.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/core/utils/validators.dart';
import 'package:christone/core/constants/firestore_paths.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _preferredNameController = TextEditingController();
  final _registerNoController = TextEditingController();
  final _budgetController = TextEditingController(text: '15000');
  
  String _department = 'Computer Science';
  int _yearOfStudy = 1;
  String _campus = 'Central Campus';
  String _mealPreference = 'Non-Veg';
  String _residentType = 'Hosteller';
  
  bool _isLoading = false;

  final List<String> _departments = [
    'Computer Science',
    'Commerce',
    'Management',
    'Arts',
    'Science',
    'Law',
    'Engineering'
  ];

  final List<int> _years = [1, 2, 3, 4, 5];
  
  final List<String> _campuses = [
    'Central Campus',
    'BGR Campus',
    'Kengeri Campus',
    'Yeshwanthpur Campus',
    'Pune Lavasa Campus',
    'Delhi NCR Campus'
  ];

  final List<String> _mealPrefs = ['Veg', 'Non-Veg', 'Jain'];
  final List<String> _residentTypes = ['Hosteller', 'Day Scholar'];

  @override
  void dispose() {
    _preferredNameController.dispose();
    _registerNoController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final userOpt = ref.read(authProvider).user;
      if (userOpt == null) throw Exception("User not logged in");

      final budget = double.tryParse(_budgetController.text) ?? 15000.0;
      
      final updatedUser = UserModel.fromEntity(userOpt.copyWith(
        preferredName: _preferredNameController.text.trim(),
        registerNumber: _registerNoController.text.trim(),
        department: _department,
        yearOfStudy: _yearOfStudy,
        campus: _campus,
        monthlyBudget: budget,
        mealPreference: _mealPreference,
        residentType: _residentType,
        isOnboarded: true,
      ));

      await FirebaseFirestore.instance
          .collection(FirestorePaths.users)
          .doc(userOpt.uid)
          .update(updatedUser.toFirestore());

      // The auth stream automatically detects the Firestore profile update.
      // Allow time for the stream to propagate before navigating.
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (mounted) {
        context.goNamed(RouteNames.home);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Profile'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome to CHRISTOne!',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Let\'s set up your profile to personalize your experience.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),
              
              AppTextField(
                controller: _preferredNameController,
                label: 'Preferred Name',
                hint: 'What should we call you?',
                validator: Validators.required('Preferred Name is required'),
              ),
              const SizedBox(height: 16),
              
              AppTextField(
                controller: _registerNoController,
                label: 'Register Number',
                hint: 'e.g. 22112233',
                validator: Validators.required('Register Number is required'),
              ),
              const SizedBox(height: 16),
              
              AppDropdown<String>(
                value: _department,
                label: 'Department',
                items: _departments.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                onChanged: (val) => setState(() => _department = val!),
              ),
              const SizedBox(height: 16),
              
              AppDropdown<int>(
                value: _yearOfStudy,
                label: 'Year of Study',
                items: _years.map((y) => DropdownMenuItem(value: y, child: Text('Year $y'))).toList(),
                onChanged: (val) => setState(() => _yearOfStudy = val!),
              ),
              const SizedBox(height: 16),
              
              AppDropdown<String>(
                value: _campus,
                label: 'Campus',
                items: _campuses.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (val) => setState(() => _campus = val!),
              ),
              const SizedBox(height: 16),
              
              AppTextField(
                controller: _budgetController,
                label: 'Monthly Budget Limit (₹)',
                hint: '15000',
                keyboardType: TextInputType.number,
                validator: Validators.required('Budget is required'),
              ),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: AppDropdown<String>(
                      value: _mealPreference,
                      label: 'Diet',
                      items: _mealPrefs.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                      onChanged: (val) => setState(() => _mealPreference = val!),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: AppDropdown<String>(
                      value: _residentType,
                      label: 'Resident Type',
                      items: _residentTypes.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                      onChanged: (val) => setState(() => _residentType = val!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              
              PrimaryButton(
                text: 'Complete Setup',
                isLoading: _isLoading,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
