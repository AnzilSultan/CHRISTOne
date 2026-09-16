import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:christone/features/campus/domain/entities/project.dart';

class ProjectModel extends Project {
  const ProjectModel({
    required super.id,
    required super.title,
    required super.description,
    required super.creatorId,
    required super.creatorName,
    required super.category,
    required super.requiredSkills,
    required super.teamSize,
    required super.currentMembers,
    required super.startDate,
    super.endDate,
    required super.status,
    required super.createdAt,
    super.department,
    super.eligibility,
    super.applicationDeadline,
  });

  factory ProjectModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ProjectModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      creatorId: data['creatorId'] ?? '',
      creatorName: data['creatorName'] ?? '',
      category: data['category'] ?? '',
      requiredSkills: List<String>.from(data['requiredSkills'] ?? []),
      teamSize: data['teamSize'] ?? 0,
      currentMembers: data['currentMembers'] ?? 0,
      startDate: data['startDate'] != null ? (data['startDate'] as Timestamp).toDate() : DateTime.now(),
      endDate: data['endDate'] != null ? (data['endDate'] as Timestamp).toDate() : null,
      status: ProjectStatus.values.firstWhere(
        (e) => e.name == (data['status'] ?? 'open'),
        orElse: () => ProjectStatus.open,
      ),
      createdAt: data['createdAt'] != null ? (data['createdAt'] as Timestamp).toDate() : DateTime.now(),
      department: data['department'] ?? 'Computer Science & Engineering',
      eligibility: data['eligibility'] ?? 'Open to all UG/PG students with required skills',
      applicationDeadline: data['applicationDeadline'] != null ? (data['applicationDeadline'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'creatorId': creatorId,
      'creatorName': creatorName,
      'category': category,
      'requiredSkills': requiredSkills,
      'teamSize': teamSize,
      'currentMembers': currentMembers,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': endDate != null ? Timestamp.fromDate(endDate!) : null,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'department': department,
      'eligibility': eligibility,
      'applicationDeadline': applicationDeadline != null ? Timestamp.fromDate(applicationDeadline!) : null,
    };
  }

  Project toEntity() {
    return Project(
      id: id,
      title: title,
      description: description,
      creatorId: creatorId,
      creatorName: creatorName,
      category: category,
      requiredSkills: requiredSkills,
      teamSize: teamSize,
      currentMembers: currentMembers,
      startDate: startDate,
      endDate: endDate,
      status: status,
      createdAt: createdAt,
      department: department,
      eligibility: eligibility,
      applicationDeadline: applicationDeadline,
    );
  }
}
