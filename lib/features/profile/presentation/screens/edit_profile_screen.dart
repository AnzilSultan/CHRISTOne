import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/shared/widgets/avatars/user_avatar.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/inputs/app_text_field.dart';
import 'package:christone/shared/widgets/inputs/app_dropdown.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _registerNoController;
  
  String _selectedDepartment = 'Computer Science';
  String _selectedSemester = '5';
  double _monthlyBudget = 10000;
  bool _isLoading = false;

  final _departments = ['Computer Science', 'Data Science', 'Economics', 'Commerce', 'Psychology'];
  final _semesters = ['1', '2', '3', '4', '5', '6', '7', '8'];

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    
    _nameController = TextEditingController(text: user?.displayName ?? '');
    _phoneController = TextEditingController(text: user?.phoneNumber ?? '');
    _registerNoController = TextEditingController(text: user?.registerNumber ?? '');
    
    if (user?.department != null && _departments.contains(user!.department)) {
      _selectedDepartment = user.department!;
    }
    
    if (user?.yearOfStudy != null) {
      // Very basic conversion: year 1 -> sem 1, year 2 -> sem 3, etc. just for UI purposes
      final sem = (user!.yearOfStudy! * 2 - 1).toString();
      if (_semesters.contains(sem)) {
        _selectedSemester = sem;
      }
    }
    
    _monthlyBudget = user?.monthlyBudget ?? 15000.0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _registerNoController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      
      final currentUser = ref.read(authProvider).user;
      if (currentUser != null) {
        final updatedUser = currentUser.copyWith(
          displayName: _nameController.text,
          phoneNumber: _phoneController.text,
          registerNumber: _registerNoController.text,
          department: _selectedDepartment,
          yearOfStudy: (int.parse(_selectedSemester) + 1) ~/ 2,
          monthlyBudget: _monthlyBudget,
        );
        
        await ref.read(authProvider.notifier).updateProfile(updatedUser);
      }
      
      if (mounted) {
        setState(() => _isLoading = false);
        AppSnackbar.showSuccess(context, 'Profile updated successfully');
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Avatar Section
              Center(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        UserAvatar(
                          imageUrl: user?.photoUrl,
                          name: user?.displayName ?? 'Student',
                          size: 100,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: context.colorScheme.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: context.colorScheme.surface, width: 2),
                            ),
                            child: Icon(
                              Icons.camera_alt,
                              color: context.colorScheme.onPrimary,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () {},
                      child: Text('Change Photo'),
                    ),
                  ],
                ),
              ),
              SizedBox(height: AppSpacing.lg),

              // Form Fields
              AppTextField(
                controller: _nameController,
                label: 'Display Name',
                prefixIcon: Icons.person_outline,
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              SizedBox(height: AppSpacing.md),
              
              AppTextField(
                controller: _phoneController,
                label: 'Phone Number',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: AppSpacing.md),

              AppTextField(
                controller: _registerNoController,
                label: 'Register Number',
                prefixIcon: Icons.badge_outlined,
              ),
              SizedBox(height: AppSpacing.md),

              AppDropdown<String>(
                label: 'Department',
                value: _selectedDepartment,
                items: _departments.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedDepartment = val);
                },
              ),
              SizedBox(height: AppSpacing.md),

              AppDropdown<String>(
                label: 'Semester',
                value: _selectedSemester,
                items: _semesters.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedSemester = val);
                },
              ),
              SizedBox(height: AppSpacing.lg),

              // Budget Slider
              Text(
                'Monthly Budget (₹${_monthlyBudget.toInt()})',
                style: context.textTheme.titleMedium,
              ),
              Slider(
                value: _monthlyBudget,
                min: 2000,
                max: 30000,
                divisions: 28,
                label: '₹${_monthlyBudget.toInt()}',
                onChanged: (val) => setState(() => _monthlyBudget = val),
              ),

              SizedBox(height: AppSpacing.xxl),

              PrimaryButton(
                text: 'Save Changes',
                onPressed: _isLoading ? null : _handleSave,
                isLoading: _isLoading,
                isFullWidth: true,
              ),
              SizedBox(height: AppSpacing.xl),
            ],
          ),
        ),
      ),
    );
  }
}
