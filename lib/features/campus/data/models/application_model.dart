import 'package:christone/features/campus/data/models/firestore_parsing.dart';
import 'package:christone/features/campus/domain/entities/application.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ApplicationModel extends Application {
  const ApplicationModel({
    required super.id,
    required super.projectId,
    required super.projectTitle,
    required super.userId,
    required super.applicantName,
    super.registerNumber,
    required super.message,
    required super.skills,
    required super.status,
    required super.selectionMode,
    required super.stipend,
    required super.appliedAt,
    super.updatedAt,
    super.respondedAt,
    super.incomeTransactionId,
  });

  /// Tolerant parser: the document id doubles as the project id, and a
  /// missing `appliedAt` (a write whose server timestamp has not resolved
  /// yet) is read as "just now" so the pending application still shows.
  factory ApplicationModel.fromMap(String id, Map<String, dynamic>? data) {
    final map = data ?? const <String, dynamic>{};
    final projectId = FirestoreParsing.string(map['projectId'], id);
    return ApplicationModel(
      id: id,
      projectId: projectId.isEmpty ? id : projectId,
      projectTitle: FirestoreParsing.string(map['projectTitle'], 'Project'),
      userId: FirestoreParsing.string(map['userId']),
      applicantName: FirestoreParsing.string(map['applicantName']),
      registerNumber: FirestoreParsing.optionalString(map['registerNumber']),
      message: FirestoreParsing.string(map['message']),
      skills: FirestoreParsing.stringList(map['skills']),
      status: ApplicationStatus.parse(map['status'] as String?),
      selectionMode: SelectionMode.parse(map['selectionMode'] as String?),
      stipend: Stipend.fromMap(FirestoreParsing.map(map['stipend'])),
      appliedAt: FirestoreParsing.date(map['appliedAt']) ?? DateTime.now(),
      updatedAt: FirestoreParsing.date(map['updatedAt']),
      respondedAt: FirestoreParsing.date(map['respondedAt']),
      incomeTransactionId: FirestoreParsing.optionalString(
        map['incomeTransactionId'],
      ),
    );
  }

  factory ApplicationModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) => ApplicationModel.fromMap(doc.id, doc.data());

  factory ApplicationModel.fromEntity(Application application) =>
      ApplicationModel(
        id: application.id,
        projectId: application.projectId,
        projectTitle: application.projectTitle,
        userId: application.userId,
        applicantName: application.applicantName,
        registerNumber: application.registerNumber,
        message: application.message,
        skills: application.skills,
        status: application.status,
        selectionMode: application.selectionMode,
        stipend: application.stipend,
        appliedAt: application.appliedAt,
        updatedAt: application.updatedAt,
        respondedAt: application.respondedAt,
        incomeTransactionId: application.incomeTransactionId,
      );

  /// Full document for a new application. Timestamps are server-assigned;
  /// `respondedAt` is set immediately for instant enrolment.
  Map<String, dynamic> toCreateMap() => {
    'id': id,
    'projectId': projectId,
    'projectTitle': projectTitle,
    'userId': userId,
    'applicantName': applicantName,
    'registerNumber': registerNumber,
    'message': message,
    'skills': skills,
    'status': status.name,
    'selectionMode': selectionMode.name,
    'stipend': stipend.toMap(),
    'appliedAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
    'respondedAt':
        status == ApplicationStatus.pending
            ? null
            : FieldValue.serverTimestamp(),
    'incomeTransactionId': null,
  };
}
