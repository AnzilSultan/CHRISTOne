import 'package:collection/collection.dart';

enum ProjectStatus { open, inProgress, completed, cancelled }

class Project {
  final String id;
  final String title;
  final String description;
  final String creatorId;
  final String creatorName;
  final String category;
  final List<String> requiredSkills;
  final int teamSize;
  final int currentMembers;
  final DateTime startDate;
  final DateTime? endDate;
  final ProjectStatus status;
  final DateTime createdAt;
  final String department;
  final String eligibility;
  final DateTime? applicationDeadline;

  const Project({
    required this.id,
    required this.title,
    required this.description,
    required this.creatorId,
    required this.creatorName,
    required this.category,
    required this.requiredSkills,
    required this.teamSize,
    required this.currentMembers,
    required this.startDate,
    this.endDate,
    required this.status,
    required this.createdAt,
    this.department = 'Computer Science & Engineering',
    this.eligibility = 'Open to all UG/PG students with required skills',
    this.applicationDeadline,
  });

  bool get isOpen => status == ProjectStatus.open && currentMembers < teamSize;

  Project copyWith({
    String? id,
    String? title,
    String? description,
    String? creatorId,
    String? creatorName,
    String? category,
    List<String>? requiredSkills,
    int? teamSize,
    int? currentMembers,
    DateTime? startDate,
    DateTime? endDate,
    ProjectStatus? status,
    DateTime? createdAt,
    String? department,
    String? eligibility,
    DateTime? applicationDeadline,
  }) {
    return Project(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      creatorId: creatorId ?? this.creatorId,
      creatorName: creatorName ?? this.creatorName,
      category: category ?? this.category,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      teamSize: teamSize ?? this.teamSize,
      currentMembers: currentMembers ?? this.currentMembers,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      department: department ?? this.department,
      eligibility: eligibility ?? this.eligibility,
      applicationDeadline: applicationDeadline ?? this.applicationDeadline,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    final listEquals = const DeepCollectionEquality().equals;

    return other is Project &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.creatorId == creatorId &&
        other.creatorName == creatorName &&
        other.category == category &&
        listEquals(other.requiredSkills, requiredSkills) &&
        other.teamSize == teamSize &&
        other.currentMembers == currentMembers &&
        other.startDate == startDate &&
        other.endDate == endDate &&
        other.status == status &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        description.hashCode ^
        creatorId.hashCode ^
        creatorName.hashCode ^
        category.hashCode ^
        const DeepCollectionEquality().hash(requiredSkills) ^
        teamSize.hashCode ^
        currentMembers.hashCode ^
        startDate.hashCode ^
        endDate.hashCode ^
        status.hashCode ^
        createdAt.hashCode;
  }
}
