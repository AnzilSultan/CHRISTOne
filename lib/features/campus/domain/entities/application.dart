enum ApplicationStatus {
  applied,
  underReview,
  selected,
  notSelected,
  pending,
  accepted,
  rejected;

  String get displayName {
    switch (this) {
      case ApplicationStatus.applied:
        return 'Applied';
      case ApplicationStatus.underReview:
      case ApplicationStatus.pending:
        return 'Under Review';
      case ApplicationStatus.selected:
      case ApplicationStatus.accepted:
        return 'Selected';
      case ApplicationStatus.notSelected:
      case ApplicationStatus.rejected:
        return 'Not Selected';
    }
  }
}

class Application {
  final String id;
  final String projectId;
  final String projectTitle;
  final String applicantId;
  final String applicantName;
  final String message;
  final ApplicationStatus status;
  final DateTime appliedAt;
  final DateTime? respondedAt;

  const Application({
    required this.id,
    required this.projectId,
    required this.projectTitle,
    required this.applicantId,
    required this.applicantName,
    required this.message,
    required this.status,
    required this.appliedAt,
    this.respondedAt,
  });

  Application copyWith({
    String? id,
    String? projectId,
    String? projectTitle,
    String? applicantId,
    String? applicantName,
    String? message,
    ApplicationStatus? status,
    DateTime? appliedAt,
    DateTime? respondedAt,
  }) {
    return Application(
      id: id ?? this.id,
      projectId: projectId ?? this.projectId,
      projectTitle: projectTitle ?? this.projectTitle,
      applicantId: applicantId ?? this.applicantId,
      applicantName: applicantName ?? this.applicantName,
      message: message ?? this.message,
      status: status ?? this.status,
      appliedAt: appliedAt ?? this.appliedAt,
      respondedAt: respondedAt ?? this.respondedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Application &&
        other.id == id &&
        other.projectId == projectId &&
        other.projectTitle == projectTitle &&
        other.applicantId == applicantId &&
        other.applicantName == applicantName &&
        other.message == message &&
        other.status == status &&
        other.appliedAt == appliedAt &&
        other.respondedAt == respondedAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        projectId.hashCode ^
        projectTitle.hashCode ^
        applicantId.hashCode ^
        applicantName.hashCode ^
        message.hashCode ^
        status.hashCode ^
        appliedAt.hashCode ^
        respondedAt.hashCode;
  }
}
