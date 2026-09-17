import 'package:christone/features/campus/data/models/firestore_parsing.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProjectModel extends Project {
  const ProjectModel({
    required super.id,
    required super.title,
    required super.description,
    required super.department,
    required super.category,
    required super.requiredSkills,
    required super.eligibility,
    required super.teamSize,
    required super.currentMembers,
    required super.startDate,
    super.endDate,
    required super.applicationDeadline,
    required super.status,
    required super.selectionMode,
    required super.stipend,
    required super.coordinatorName,
    required super.coordinatorEmail,
    super.createdAt,
  });

  /// Throws [FormatException] when the document cannot describe a project
  /// (no title or no usable start date). Everything else falls back to a
  /// safe default so a partially filled document still renders.
  factory ProjectModel.fromMap(String id, Map<String, dynamic>? data) {
    final map = data ?? const <String, dynamic>{};
    final title = FirestoreParsing.string(map['title']);
    final startDate = FirestoreParsing.date(map['startDate']);
    if (title.isEmpty || startDate == null) {
      throw FormatException('Malformed project $id');
    }
    final category = ProjectCategory.tryParse(map['category'] as String?);
    if (category == null) {
      throw FormatException('Project $id has an unknown category');
    }
    final deadline =
        FirestoreParsing.date(map['applicationDeadline']) ?? startDate;
    return ProjectModel(
      id: id,
      title: title,
      description: FirestoreParsing.string(map['description']),
      department: FirestoreParsing.string(map['department']),
      category: category,
      requiredSkills: FirestoreParsing.stringList(map['requiredSkills']),
      eligibility: Eligibility.fromMap(
        FirestoreParsing.map(map['eligibility']),
      ),
      teamSize: FirestoreParsing.integer(map['teamSize']),
      currentMembers: FirestoreParsing.integer(map['currentMembers']),
      startDate: startDate,
      endDate: FirestoreParsing.date(map['endDate']),
      applicationDeadline: deadline,
      status: ProjectStatus.parse(map['status'] as String?),
      selectionMode: SelectionMode.parse(map['selectionMode'] as String?),
      stipend: Stipend.fromMap(FirestoreParsing.map(map['stipend'])),
      coordinatorName: FirestoreParsing.string(map['coordinatorName']),
      coordinatorEmail: FirestoreParsing.string(map['coordinatorEmail']),
      createdAt: FirestoreParsing.date(map['createdAt']),
    );
  }

  factory ProjectModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) => ProjectModel.fromMap(doc.id, doc.data());

  factory ProjectModel.fromEntity(Project project) => ProjectModel(
    id: project.id,
    title: project.title,
    description: project.description,
    department: project.department,
    category: project.category,
    requiredSkills: project.requiredSkills,
    eligibility: project.eligibility,
    teamSize: project.teamSize,
    currentMembers: project.currentMembers,
    startDate: project.startDate,
    endDate: project.endDate,
    applicationDeadline: project.applicationDeadline,
    status: project.status,
    selectionMode: project.selectionMode,
    stipend: project.stipend,
    coordinatorName: project.coordinatorName,
    coordinatorEmail: project.coordinatorEmail,
    createdAt: project.createdAt,
  );

  Map<String, dynamic> toFirestore() => {
    'id': id,
    'title': title,
    'description': description,
    'department': department,
    'category': category.name,
    'requiredSkills': requiredSkills,
    'eligibility': eligibility.toMap(),
    'teamSize': teamSize,
    'currentMembers': currentMembers,
    'startDate': Timestamp.fromDate(startDate),
    'endDate': FirestoreParsing.timestamp(endDate),
    'applicationDeadline': Timestamp.fromDate(applicationDeadline),
    'status': status.name,
    'selectionMode': selectionMode.name,
    'stipend': stipend.toMap(),
    'coordinatorName': coordinatorName,
    'coordinatorEmail': coordinatorEmail,
    'createdAt': FirestoreParsing.timestamp(createdAt),
  };
}
