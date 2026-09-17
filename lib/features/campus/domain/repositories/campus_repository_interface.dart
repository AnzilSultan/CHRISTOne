import 'package:christone/core/errors/failures.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:christone/features/campus/domain/entities/application.dart';
import 'package:christone/features/campus/domain/entities/event.dart';
import 'package:christone/features/campus/domain/entities/event_registration.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:dartz/dartz.dart';

abstract class ICampusRepository {
  // ───────────── Public catalogue ─────────────

  /// Every project, open ones first (soonest deadline first), then the rest.
  Stream<List<Project>> watchProjects({ProjectCategory? category});

  /// Events from the start of today onwards, soonest first.
  Stream<List<Event>> watchUpcomingEvents({EventCategory? category});

  Future<Either<Failure, Project>> getProject(String id);
  Future<Either<Failure, Event>> getEvent(String id);

  /// Live single documents; the stream errors with a [NotFoundFailure] when
  /// the document does not exist.
  Stream<Project> watchProject(String id);
  Stream<Event> watchEvent(String id);

  // ───────────── Applications (users/{uid}/applications/{projectId}) ─────────────

  Stream<List<Application>> watchMyApplications(String uid);
  Stream<Application?> watchApplication(String uid, String projectId);

  /// Applies inside a Firestore transaction: one application per project,
  /// project must be open, deadline not passed, applicant eligible. Instant
  /// projects enrol immediately (and take a seat); reviewed projects create a
  /// pending application.
  Future<Either<Failure, Application>> applyToProject({
    required AppUser applicant,
    required String projectId,
    required String message,
    required List<String> skills,
  });

  /// Marks a pending application as withdrawn (history is kept).
  Future<Either<Failure, void>> withdrawApplication(
    String uid,
    String projectId,
  );

  /// Records an accepted, paid application's stipend as income exactly once
  /// and returns the application with `incomeTransactionId` set.
  Future<Either<Failure, Application>> recordProjectIncome(
    String uid,
    String projectId,
  );

  // ───────────── Registrations (users/{uid}/registrations/{eventId}) ─────────────

  Stream<List<EventRegistration>> watchMyRegistrations(String uid);
  Stream<EventRegistration?> watchRegistration(String uid, String eventId);

  /// Registers inside a Firestore transaction (capacity, open state and
  /// deadline are checked against the live document) and, when [recordFee] is
  /// true and the event charges a fee, writes the fee expense atomically.
  Future<Either<Failure, EventRegistration>> registerForEvent({
    required AppUser user,
    required String eventId,
    bool recordFee = true,
  });

  /// Marks the registration cancelled and frees the seat. Any fee expense is
  /// left in the ledger as history.
  Future<Either<Failure, void>> cancelRegistration(String uid, String eventId);
}
