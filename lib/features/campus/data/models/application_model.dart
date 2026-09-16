import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:christone/features/campus/domain/entities/application.dart';

class ApplicationModel extends Application {
  const ApplicationModel({
    required super.id,
    required super.projectId,
    required super.projectTitle,
    required super.applicantId,
    required super.applicantName,
    required super.message,
    required super.status,
    required super.appliedAt,
    super.respondedAt,
  });

  factory ApplicationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ApplicationModel(
      id: doc.id,
      projectId: data['projectId'] ?? '',
      projectTitle: data['projectTitle'] ?? '',
      applicantId: data['applicantId'] ?? '',
      applicantName: data['applicantName'] ?? '',
      message: data['message'] ?? '',
      status: ApplicationStatus.values.firstWhere(
        (e) => e.name == (data['status'] ?? 'pending'),
        orElse: () => ApplicationStatus.pending,
      ),
      appliedAt: (data['appliedAt'] as Timestamp).toDate(),
      respondedAt: data['respondedAt'] != null ? (data['respondedAt'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'projectId': projectId,
      'projectTitle': projectTitle,
      'applicantId': applicantId,
      'applicantName': applicantName,
      'message': message,
      'status': status.name,
      'appliedAt': Timestamp.fromDate(appliedAt),
      'respondedAt': respondedAt != null ? Timestamp.fromDate(respondedAt!) : null,
    };
  }

  Application toEntity() {
    return Application(
      id: id,
      projectId: projectId,
      projectTitle: projectTitle,
      applicantId: applicantId,
      applicantName: applicantName,
      message: message,
      status: status,
      appliedAt: appliedAt,
      respondedAt: respondedAt,
    );
  }
}
