import 'package:christone/features/campus/domain/entities/application.dart';
import 'package:christone/features/campus/domain/entities/event.dart';
import 'package:christone/features/campus/domain/entities/event_registration.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';

/// Pure business rules for applying to projects and registering for events.
/// The repository evaluates these inside Firestore transactions against the
/// freshly read documents; the UI uses them to explain disabled actions.
abstract final class CampusRules {
  /// Why the student may not apply to [project] right now, or null when the
  /// application should go ahead.
  static String? applyBlocker({
    required Project project,
    required Application? existing,
    required int? yearOfStudy,
    required String? department,
    DateTime? now,
  }) {
    if (existing != null && existing.isActive) {
      switch (existing.status) {
        case ApplicationStatus.pending:
          return 'You have already applied to this project. It is awaiting review.';
        case ApplicationStatus.accepted:
          return 'You are already a member of this project.';
        case ApplicationStatus.rejected:
          return 'Your application to this project was not selected.';
        case ApplicationStatus.withdrawn:
          break;
      }
    }
    final projectBlocker = project.applicationBlocker(now);
    if (projectBlocker != null) return projectBlocker;
    final eligibility = project.eligibility.evaluate(
      yearOfStudy: yearOfStudy,
      department: department,
    );
    if (!eligibility.isEligible) return eligibility.reason;
    return null;
  }

  /// The status a brand-new application gets: instant projects enrol the
  /// student straight away (the caller has already checked for a free seat),
  /// reviewed projects wait for the coordinator.
  static ApplicationStatus initialStatus(Project project) =>
      project.isInstant
          ? ApplicationStatus.accepted
          : ApplicationStatus.pending;

  /// Why the student may not register for [event] right now, or null.
  static String? registerBlocker({
    required Event event,
    required EventRegistration? existing,
    DateTime? now,
  }) {
    if (existing != null && existing.isActive) {
      return 'You are already registered for this event.';
    }
    return event.registrationBlocker(now);
  }

  /// Why an active registration cannot be cancelled, or null.
  static String? cancelBlocker({
    required EventRegistration? existing,
    DateTime? now,
  }) {
    if (existing == null || !existing.isActive) {
      return 'You are not registered for this event.';
    }
    if (!existing.canCancel(now)) {
      return 'Registrations for past events cannot be cancelled.';
    }
    return null;
  }

  /// Ledger category for an event's entry fee.
  static TransactionCategory feeCategory(EventCategory category) {
    switch (category) {
      case EventCategory.cultural:
      case EventCategory.sports:
      case EventCategory.communityLunch:
        return TransactionCategory.entertainment;
      case EventCategory.workshop:
      case EventCategory.seminar:
      case EventCategory.hackathon:
        return TransactionCategory.academics;
    }
  }
}
