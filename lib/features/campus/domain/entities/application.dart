import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:collection/collection.dart';

enum ApplicationStatus {
  pending('Pending'),
  accepted('Accepted'),
  rejected('Not selected'),
  withdrawn('Withdrawn');

  const ApplicationStatus(this.displayName);

  final String displayName;

  static ApplicationStatus parse(String? raw) => values.firstWhere(
    (s) => s.name == raw,
    orElse: () => ApplicationStatus.pending,
  );
}

/// A student's application to a project, stored once per project at
/// users/{uid}/applications/{projectId}. Withdrawn applications are kept as
/// history and may be replaced by a fresh application.
class Application {
  final String id;
  final String projectId;
  final String projectTitle;
  final String userId;
  final String applicantName;
  final String? registerNumber;
  final String message;
  final List<String> skills;
  final ApplicationStatus status;
  final SelectionMode selectionMode;
  final Stipend stipend;
  final DateTime appliedAt;
  final DateTime? updatedAt;
  final DateTime? respondedAt;
  final String? incomeTransactionId;

  const Application({
    required this.id,
    required this.projectId,
    required this.projectTitle,
    required this.userId,
    required this.applicantName,
    this.registerNumber,
    required this.message,
    required this.skills,
    required this.status,
    required this.selectionMode,
    required this.stipend,
    required this.appliedAt,
    this.updatedAt,
    this.respondedAt,
    this.incomeTransactionId,
  });

  bool get isPending => status == ApplicationStatus.pending;
  bool get isAccepted => status == ApplicationStatus.accepted;
  bool get isRejected => status == ApplicationStatus.rejected;
  bool get isWithdrawn => status == ApplicationStatus.withdrawn;

  /// An application still counts against the "one per project" rule unless it
  /// was withdrawn.
  bool get isActive => !isWithdrawn;

  bool get canWithdraw => isPending;
  bool get incomeRecorded =>
      incomeTransactionId != null && incomeTransactionId!.isNotEmpty;
  bool get canRecordIncome => isAccepted && stipend.isPaid && !incomeRecorded;

  Application copyWith({
    ApplicationStatus? status,
    DateTime? updatedAt,
    DateTime? respondedAt,
    String? incomeTransactionId,
  }) {
    return Application(
      id: id,
      projectId: projectId,
      projectTitle: projectTitle,
      userId: userId,
      applicantName: applicantName,
      registerNumber: registerNumber,
      message: message,
      skills: skills,
      status: status ?? this.status,
      selectionMode: selectionMode,
      stipend: stipend,
      appliedAt: appliedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      respondedAt: respondedAt ?? this.respondedAt,
      incomeTransactionId: incomeTransactionId ?? this.incomeTransactionId,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Application &&
          other.id == id &&
          other.projectId == projectId &&
          other.projectTitle == projectTitle &&
          other.userId == userId &&
          other.applicantName == applicantName &&
          other.registerNumber == registerNumber &&
          other.message == message &&
          const ListEquality<String>().equals(other.skills, skills) &&
          other.status == status &&
          other.selectionMode == selectionMode &&
          other.stipend == stipend &&
          other.appliedAt == appliedAt &&
          other.updatedAt == updatedAt &&
          other.respondedAt == respondedAt &&
          other.incomeTransactionId == incomeTransactionId;

  @override
  int get hashCode => Object.hash(
    id,
    projectId,
    projectTitle,
    userId,
    applicantName,
    registerNumber,
    message,
    const ListEquality<String>().hash(skills),
    status,
    selectionMode,
    stipend,
    appliedAt,
    updatedAt,
    respondedAt,
    incomeTransactionId,
  );

  @override
  String toString() => 'Application($projectId, ${status.name})';
}
