import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/inputs/app_text_field.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import '../providers/campus_provider.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';

class ApplicationFormScreen extends ConsumerStatefulWidget {
  final String projectId;
  final String projectTitle;

  const ApplicationFormScreen({
    super.key, 
    required this.projectId,
    required this.projectTitle,
  });

  @override
  ConsumerState<ApplicationFormScreen> createState() => _ApplicationFormScreenState();
}

class _ApplicationFormScreenState extends ConsumerState<ApplicationFormScreen> {
  final _messageController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitApplication() async {
    if (_messageController.text.trim().isEmpty) {
      AppSnackbar.showError(context, 'Please provide a message');
      return;
    }

    setState(() => _isSubmitting = true);

    final user = ref.read(authProvider).user;
    if (user == null) {
      AppSnackbar.showError(context, 'You must be logged in to apply');
      return;
    }

    final result = await ref.read(campusRepositoryProvider).applyToProject(
      projectId: widget.projectId,
      projectTitle: widget.projectTitle,
      applicantId: user.uid,
      applicantName: user.displayName,
      message: _messageController.text.trim(),
    );

    setState(() => _isSubmitting = false);

    result.fold(
      (failure) => AppSnackbar.showError(context, failure.message),
      (_) {
        AppSnackbar.showSuccess(context, 'Application submitted successfully');
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Apply to Join'),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.edgeInsetsAllNormal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Applying for:',
              style: context.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.tiny),
            Text(
              widget.projectTitle,
              style: context.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.large),
            
            Text(
              'Why do you want to join this project?',
              style: context.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.small),
            AppTextField(
              label: 'Message',
              controller: _messageController,
              hint: 'Describe your skills and why you are a good fit...',
              maxLines: 6,
            ),
          ],
        ),
      ),
      bottomNavigationBar: Padding(
        padding: AppSpacing.edgeInsetsAllNormal,
        child: PrimaryButton(
          text: 'Submit Application',
          isLoading: _isSubmitting,
          onPressed: _submitApplication,
        ),
      ),
    );
  }
}
