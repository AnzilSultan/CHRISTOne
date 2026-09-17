import 'package:christone/config/theme/app_spacing.dart';
import 'package:christone/core/extensions/context_extensions.dart';
import 'package:christone/core/utils/validators.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:christone/features/campus/domain/services/campus_rules.dart';
import 'package:christone/features/campus/presentation/providers/campus_provider.dart';
import 'package:christone/features/campus/presentation/widgets/campus_status.dart';
import 'package:christone/features/campus/presentation/widgets/eligibility_card.dart';
import 'package:christone/shared/widgets/badges/status_badge.dart';
import 'package:christone/shared/widgets/buttons/primary_button.dart';
import 'package:christone/shared/widgets/feedback/app_snackbar.dart';
import 'package:christone/shared/widgets/feedback/empty_state.dart';
import 'package:christone/shared/widgets/feedback/error_state.dart';
import 'package:christone/shared/widgets/feedback/shimmer_loading.dart';
import 'package:christone/shared/widgets/inputs/app_text_field.dart';
import 'package:christone/shared/widgets/layout/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

const int _maxMessageLength = 600;
const int _maxSkills = 10;

class ApplicationFormScreen extends ConsumerWidget {
  final String projectId;

  const ApplicationFormScreen({super.key, required this.projectId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectAsync = ref.watch(projectDetailProvider(projectId));
    return Scaffold(
      appBar: AppBar(title: const Text('Apply')),
      body: SafeArea(
        child: projectAsync.when(
          loading:
              () => Padding(
                padding: AppSpacing.paddingAllLg,
                child: ShimmerLoading.detail(),
              ),
          error:
              (error, _) => ErrorState(
                error: error,
                onRetry: () => ref.invalidate(projectDetailProvider(projectId)),
              ),
          data: (project) => _ApplicationForm(project: project),
        ),
      ),
    );
  }
}

class _ApplicationForm extends ConsumerStatefulWidget {
  final Project project;

  const _ApplicationForm({required this.project});

  @override
  ConsumerState<_ApplicationForm> createState() => _ApplicationFormState();
}

class _ApplicationFormState extends ConsumerState<_ApplicationForm> {
  final _formKey = GlobalKey<FormState>();
  final _messageController = TextEditingController();
  final _skillController = TextEditingController();
  final Set<String> _skills = <String>{};
  bool _submitting = false;

  Project get project => widget.project;

  @override
  void dispose() {
    _messageController.dispose();
    _skillController.dispose();
    super.dispose();
  }

  void _toggleSkill(String skill, bool selected) {
    setState(() {
      if (selected) {
        if (_skills.length < _maxSkills) _skills.add(skill);
      } else {
        _skills.remove(skill);
      }
    });
  }

  void _addCustomSkill(String raw) {
    final skill = raw.trim();
    if (skill.isEmpty) return;
    if (_skills.length >= _maxSkills) {
      AppSnackbar.show(context, 'You can list up to $_maxSkills skills.');
      return;
    }
    final duplicate = _skills.any(
      (s) => s.toLowerCase() == skill.toLowerCase(),
    );
    setState(() {
      if (!duplicate) _skills.add(skill);
      _skillController.clear();
    });
  }

  Future<void> _submit() async {
    context.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final user = ref.read(currentUserProvider);
    if (user == null) {
      AppSnackbar.showError(context, 'Please sign in to apply.');
      return;
    }
    setState(() => _submitting = true);
    final result = await ref
        .read(campusRepositoryProvider)
        .applyToProject(
          applicant: user,
          projectId: project.id,
          message: _messageController.text,
          skills: _skills.toList(growable: false),
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    result.fold((failure) => AppSnackbar.showError(context, failure.message), (
      application,
    ) {
      AppSnackbar.showSuccess(
        context,
        application.isAccepted
            ? 'You are in. Welcome to ${project.title}.'
            : 'Application sent. You will hear back after review.',
      );
      context.pop(true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final existingAsync = ref.watch(applicationForProjectProvider(project.id));

    return existingAsync.when(
      loading:
          () => Padding(
            padding: AppSpacing.paddingAllLg,
            child: ShimmerLoading.detail(),
          ),
      error:
          (error, _) => ErrorState(
            error: error,
            onRetry:
                () => ref.invalidate(applicationForProjectProvider(project.id)),
          ),
      data: (existing) {
        final blocker = CampusRules.applyBlocker(
          project: project,
          existing: existing,
          yearOfStudy: user?.yearOfStudy,
          department: user?.department,
        );
        if (blocker != null) {
          return EmptyState(
            icon: Icons.lock_outline_rounded,
            title: 'You cannot apply right now',
            message: blocker,
            actionLabel: 'Back to project',
            onAction: () => context.pop(),
          );
        }
        return Form(
          key: _formKey,
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project.title,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    StatusBadge(
                      label: project.selectionMode.displayName,
                      status:
                          project.isInstant
                              ? BadgeStatus.accepted
                              : BadgeStatus.info,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        project.isInstant
                            ? 'You join immediately if a seat is free.'
                            : 'The coordinator reviews applications after the deadline.',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: context.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                EligibilityCard(eligibility: project.eligibility, user: user),
                const SizedBox(height: AppSpacing.lg),
                if (user != null) ...[
                  _ApplicantSummary(
                    name: user.nameOrEmail,
                    registerNumber: user.registerNumber,
                    academicSummary: user.academicSummary,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                const SectionHeader(title: 'Why do you want to join?'),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: 'Message to the coordinator',
                  hint: 'Tell them what you would bring to the team',
                  controller: _messageController,
                  maxLines: 6,
                  maxLength: _maxMessageLength,
                  enabled: !_submitting,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.newline,
                  validator: Validators.required(
                    'Tell the coordinator why you want to join.',
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'Your skills'),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  project.requiredSkills.isEmpty
                      ? 'Add the skills you would bring.'
                      : 'Tap the skills you have, or add your own.',
                  style: context.textTheme.bodySmall?.copyWith(
                    color: context.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final skill in project.requiredSkills)
                      FilterChip(
                        label: Text(skill),
                        selected: _skills.contains(skill),
                        onSelected:
                            _submitting ? null : (v) => _toggleSkill(skill, v),
                      ),
                    for (final skill in _skills.where(
                      (s) => !project.requiredSkills.contains(s),
                    ))
                      InputChip(
                        label: Text(skill),
                        onDeleted:
                            _submitting
                                ? null
                                : () => _toggleSkill(skill, false),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: 'Add a skill',
                  hint: 'e.g. Figma, Public speaking',
                  controller: _skillController,
                  enabled: !_submitting,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  maxLength: 30,
                  onFieldSubmitted: _addCustomSkill,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.add_rounded),
                    tooltip: 'Add skill',
                    onPressed:
                        _submitting
                            ? null
                            : () => _addCustomSkill(_skillController.text),
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                PrimaryButton(
                  text:
                      project.isInstant ? 'Join project' : 'Submit application',
                  icon:
                      project.isInstant
                          ? Icons.bolt_rounded
                          : Icons.send_rounded,
                  isLoading: _submitting,
                  onPressed: _submit,
                ),
                if (project.stipend.isPaid) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Stipend: ${project.stipend.label}. Record it as income once accepted.',
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: context.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ApplicantSummary extends StatelessWidget {
  final String name;
  final String? registerNumber;
  final String? academicSummary;

  const _ApplicantSummary({
    required this.name,
    required this.registerNumber,
    required this.academicSummary,
  });

  @override
  Widget build(BuildContext context) {
    final details = <String>[
      if (registerNumber != null && registerNumber!.isNotEmpty) registerNumber!,
      if (academicSummary != null && academicSummary!.isNotEmpty)
        academicSummary!,
    ];
    return Row(
      children: [
        Icon(Icons.badge_outlined, color: context.colorScheme.primary),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Applying as $name',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                details.isEmpty
                    ? 'Complete your profile so coordinators can identify you.'
                    : details.join('  |  '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
