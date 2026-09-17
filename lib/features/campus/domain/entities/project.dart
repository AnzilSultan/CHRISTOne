import 'dart:math' as math;

import 'package:collection/collection.dart';

enum ProjectCategory {
  technical('Technical'),
  academic('Academic'),
  cultural('Cultural'),
  social('Social'),
  research('Research'),
  campusJob('Campus Job');

  const ProjectCategory(this.displayName);

  final String displayName;

  static ProjectCategory? tryParse(String? raw) {
    if (raw == null) return null;
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return null;
  }
}

enum ProjectStatus {
  open('Open'),
  inProgress('In progress'),
  closed('Closed');

  const ProjectStatus(this.displayName);

  final String displayName;

  static ProjectStatus parse(String? raw) => values.firstWhere(
    (s) => s.name == raw,
    orElse: () => ProjectStatus.closed,
  );
}

enum SelectionMode {
  instant('Open enrolment'),
  review('Reviewed selection');

  const SelectionMode(this.displayName);

  final String displayName;

  static SelectionMode parse(String? raw) => values.firstWhere(
    (s) => s.name == raw,
    orElse: () => SelectionMode.review,
  );
}

enum StipendType {
  monthly('per month'),
  oneTime('one-time'),
  none('none');

  const StipendType(this.label);

  final String label;

  static StipendType parse(String? raw) =>
      values.firstWhere((s) => s.name == raw, orElse: () => StipendType.none);
}

/// Money attached to a project. `amount` is in rupees; `type` says how often
/// it is paid. A stipend with no amount or of type `none` is unpaid.
class Stipend {
  final double amount;
  final StipendType type;

  const Stipend({required this.amount, required this.type});

  static const Stipend none = Stipend(amount: 0, type: StipendType.none);

  bool get isPaid => amount > 0 && type != StipendType.none;

  Map<String, dynamic> toMap() => {'amount': amount, 'type': type.name};

  factory Stipend.fromMap(Map<String, dynamic>? map) {
    if (map == null) return none;
    final rawAmount = map['amount'];
    final amount =
        rawAmount is num && !rawAmount.isNaN && rawAmount > 0
            ? rawAmount.toDouble()
            : 0.0;
    final type = StipendType.parse(map['type'] as String?);
    if (amount <= 0 || type == StipendType.none) return none;
    return Stipend(amount: amount, type: type);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Stipend && other.amount == amount && other.type == type;

  @override
  int get hashCode => Object.hash(amount, type);
}

/// Outcome of checking a student against a project's [Eligibility].
class EligibilityResult {
  final bool isEligible;
  final String? reason;

  const EligibilityResult.eligible() : isEligible = true, reason = null;

  const EligibilityResult.ineligible(String this.reason) : isEligible = false;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EligibilityResult &&
          other.isEligible == isEligible &&
          other.reason == reason;

  @override
  int get hashCode => Object.hash(isEligible, reason);
}

/// Who may apply: a year-of-study window and an optional department list
/// (empty means any department).
class Eligibility {
  final int minYear;
  final int? maxYear;
  final List<String> departments;
  final String description;

  const Eligibility({
    this.minYear = 1,
    this.maxYear,
    this.departments = const [],
    this.description = '',
  });

  bool get isOpenToAllYears => minYear <= 1 && maxYear == null;
  bool get isOpenToAllDepartments => departments.isEmpty;

  /// Short human summary such as `Years 2-4 / Computer Science, Data Science`.
  String get summary {
    final parts = <String>[];
    if (isOpenToAllYears) {
      parts.add('All years');
    } else if (maxYear == null) {
      parts.add('Year $minYear and above');
    } else if (maxYear == minYear) {
      parts.add('Year $minYear only');
    } else {
      parts.add('Years $minYear-$maxYear');
    }
    parts.add(
      isOpenToAllDepartments ? 'All departments' : departments.join(', '),
    );
    return parts.join(' / ');
  }

  /// Evaluates the signed-in student's profile. A missing profile value that
  /// matters for this project is treated as not eligible with a clear reason
  /// so the student knows what to fill in.
  EligibilityResult evaluate({int? yearOfStudy, String? department}) {
    if (!isOpenToAllYears) {
      if (yearOfStudy == null) {
        return const EligibilityResult.ineligible(
          'Add your year of study to your profile to check eligibility.',
        );
      }
      if (yearOfStudy < minYear) {
        return EligibilityResult.ineligible(
          'Open to year $minYear students and above.',
        );
      }
      final max = maxYear;
      if (max != null && yearOfStudy > max) {
        return EligibilityResult.ineligible(
          max == minYear
              ? 'Open to year $minYear students only.'
              : 'Open to years $minYear to $max only.',
        );
      }
    }
    if (!isOpenToAllDepartments) {
      final own = department?.trim().toLowerCase();
      if (own == null || own.isEmpty) {
        return const EligibilityResult.ineligible(
          'Add your department to your profile to check eligibility.',
        );
      }
      final allowed = departments.any((d) => d.trim().toLowerCase() == own);
      if (!allowed) {
        return EligibilityResult.ineligible(
          'Open to ${departments.join(', ')} students only.',
        );
      }
    }
    return const EligibilityResult.eligible();
  }

  Map<String, dynamic> toMap() => {
    'minYear': minYear,
    'maxYear': maxYear,
    'departments': departments,
    'description': description,
  };

  factory Eligibility.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const Eligibility();
    final rawMin = map['minYear'];
    final rawMax = map['maxYear'];
    final rawDepartments = map['departments'];
    return Eligibility(
      minYear: rawMin is num && rawMin >= 1 ? rawMin.toInt() : 1,
      maxYear: rawMax is num && rawMax >= 1 ? rawMax.toInt() : null,
      departments:
          rawDepartments is List
              ? rawDepartments
                  .whereType<String>()
                  .map((d) => d.trim())
                  .where((d) => d.isNotEmpty)
                  .toList(growable: false)
              : const [],
      description: (map['description'] as String?)?.trim() ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Eligibility &&
          other.minYear == minYear &&
          other.maxYear == maxYear &&
          const ListEquality<String>().equals(other.departments, departments) &&
          other.description == description;

  @override
  int get hashCode => Object.hash(
    minYear,
    maxYear,
    const ListEquality<String>().hash(departments),
    description,
  );
}

/// A campus project or in-house job students can apply to. Public, read-only
/// data at projects/{id}; only `currentMembers` is touched by clients.
class Project {
  final String id;
  final String title;
  final String description;
  final String department;
  final ProjectCategory category;
  final List<String> requiredSkills;
  final Eligibility eligibility;
  final int teamSize;
  final int currentMembers;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime applicationDeadline;
  final ProjectStatus status;
  final SelectionMode selectionMode;
  final Stipend stipend;
  final String coordinatorName;
  final String coordinatorEmail;
  final DateTime? createdAt;

  const Project({
    required this.id,
    required this.title,
    required this.description,
    required this.department,
    required this.category,
    required this.requiredSkills,
    required this.eligibility,
    required this.teamSize,
    required this.currentMembers,
    required this.startDate,
    this.endDate,
    required this.applicationDeadline,
    required this.status,
    required this.selectionMode,
    required this.stipend,
    required this.coordinatorName,
    required this.coordinatorEmail,
    this.createdAt,
  });

  bool get isOpen => status == ProjectStatus.open;
  bool get isInstant => selectionMode == SelectionMode.instant;
  int get seatsLeft => math.max(0, teamSize - currentMembers);
  bool get isFull => teamSize > 0 && currentMembers >= teamSize;
  double get fillRatio =>
      teamSize <= 0 ? 0 : (currentMembers / teamSize).clamp(0, 1).toDouble();

  bool deadlinePassed([DateTime? now]) =>
      (now ?? DateTime.now()).isAfter(applicationDeadline);

  /// Whether the project accepts new applications right now, before looking
  /// at the student's own eligibility or history. Instant projects stop once
  /// they are full; reviewed projects keep taking applications until the
  /// deadline or the coordinator closes them.
  bool acceptsApplications([DateTime? now]) =>
      isOpen && !deadlinePassed(now) && !(isInstant && isFull);

  /// Why [acceptsApplications] is false, phrased for the student.
  String? applicationBlocker([DateTime? now]) {
    if (!isOpen) {
      return status == ProjectStatus.inProgress
          ? 'This project is already in progress.'
          : 'This project is closed to applications.';
    }
    if (deadlinePassed(now)) return 'The application deadline has passed.';
    if (isInstant && isFull) return 'All seats on this project are taken.';
    return null;
  }

  Project copyWith({
    int? currentMembers,
    ProjectStatus? status,
    DateTime? applicationDeadline,
    SelectionMode? selectionMode,
    Stipend? stipend,
    Eligibility? eligibility,
    int? teamSize,
  }) {
    return Project(
      id: id,
      title: title,
      description: description,
      department: department,
      category: category,
      requiredSkills: requiredSkills,
      eligibility: eligibility ?? this.eligibility,
      teamSize: teamSize ?? this.teamSize,
      currentMembers: currentMembers ?? this.currentMembers,
      startDate: startDate,
      endDate: endDate,
      applicationDeadline: applicationDeadline ?? this.applicationDeadline,
      status: status ?? this.status,
      selectionMode: selectionMode ?? this.selectionMode,
      stipend: stipend ?? this.stipend,
      coordinatorName: coordinatorName,
      coordinatorEmail: coordinatorEmail,
      createdAt: createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Project &&
          other.id == id &&
          other.title == title &&
          other.description == description &&
          other.department == department &&
          other.category == category &&
          const ListEquality<String>().equals(
            other.requiredSkills,
            requiredSkills,
          ) &&
          other.eligibility == eligibility &&
          other.teamSize == teamSize &&
          other.currentMembers == currentMembers &&
          other.startDate == startDate &&
          other.endDate == endDate &&
          other.applicationDeadline == applicationDeadline &&
          other.status == status &&
          other.selectionMode == selectionMode &&
          other.stipend == stipend &&
          other.coordinatorName == coordinatorName &&
          other.coordinatorEmail == coordinatorEmail &&
          other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    department,
    category,
    const ListEquality<String>().hash(requiredSkills),
    eligibility,
    teamSize,
    currentMembers,
    startDate,
    endDate,
    applicationDeadline,
    status,
    selectionMode,
    stipend,
    coordinatorName,
    coordinatorEmail,
    createdAt,
  );

  @override
  String toString() =>
      'Project($id, $title, ${status.name}, $currentMembers/$teamSize)';
}
