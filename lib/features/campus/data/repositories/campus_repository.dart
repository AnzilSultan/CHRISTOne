import 'dart:developer' as developer;

import 'package:christone/core/constants/firestore_paths.dart';
import 'package:christone/core/errors/exceptions.dart';
import 'package:christone/core/errors/failures.dart';
import 'package:christone/core/extensions/date_extensions.dart';
import 'package:christone/core/extensions/num_extensions.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:christone/features/campus/data/models/application_model.dart';
import 'package:christone/features/campus/data/models/event_model.dart';
import 'package:christone/features/campus/data/models/event_registration_model.dart';
import 'package:christone/features/campus/data/models/project_model.dart';
import 'package:christone/features/campus/domain/entities/application.dart';
import 'package:christone/features/campus/domain/entities/event.dart';
import 'package:christone/features/campus/domain/entities/event_registration.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:christone/features/campus/domain/repositories/campus_repository_interface.dart';
import 'package:christone/features/campus/domain/services/campus_rules.dart';
import 'package:christone/features/dashboard/data/models/transaction_model.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:christone/features/dashboard/domain/repositories/dashboard_repository_interface.dart';
import 'package:christone/features/notifications/domain/entities/app_notification.dart';
import 'package:christone/features/notifications/domain/repositories/notifications_repository_interface.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:dartz/dartz.dart';

class CampusRepository implements ICampusRepository {
  final FirebaseFirestore _firestore;
  final IDashboardRepository _dashboard;
  final INotificationsRepository _notifications;

  CampusRepository(
    this._firestore, {
    required IDashboardRepository dashboardRepository,
    required INotificationsRepository notificationsRepository,
  }) : _dashboard = dashboardRepository,
       _notifications = notificationsRepository;

  static const String _log = 'christone';
  static const String _myApplicationsRoute = '/campus/my-applications';
  static const String _transactionsRoute = '/dashboard/transactions';

  CollectionReference<Map<String, dynamic>> get _projects =>
      _firestore.collection(FirestorePaths.projects);

  CollectionReference<Map<String, dynamic>> get _events =>
      _firestore.collection(FirestorePaths.events);

  CollectionReference<Map<String, dynamic>> _applications(String uid) =>
      _firestore.collection(FirestorePaths.userApplications(uid));

  CollectionReference<Map<String, dynamic>> _registrations(String uid) =>
      _firestore.collection(FirestorePaths.userRegistrations(uid));

  CollectionReference<Map<String, dynamic>> _transactions(String uid) =>
      _firestore.collection(FirestorePaths.userTransactions(uid));

  /// Parses every document it can and logs the ones it cannot, so a single
  /// bad record never blanks a whole list.
  List<T> _parseAll<T>(
    QuerySnapshot<Map<String, dynamic>> snapshot,
    T Function(DocumentSnapshot<Map<String, dynamic>> doc) parse,
    String what,
  ) {
    final result = <T>[];
    for (final doc in snapshot.docs) {
      try {
        result.add(parse(doc));
      } on FormatException catch (e) {
        developer.log(
          'Skipping malformed $what ${doc.id}',
          error: e,
          name: _log,
        );
      }
    }
    return result;
  }

  static int _statusRank(ProjectStatus status) {
    switch (status) {
      case ProjectStatus.open:
        return 0;
      case ProjectStatus.inProgress:
        return 1;
      case ProjectStatus.closed:
        return 2;
    }
  }

  // ───────────── Public catalogue ─────────────

  @override
  Stream<List<Project>> watchProjects({ProjectCategory? category}) {
    return _projects.snapshots().map((snapshot) {
      final projects =
          _parseAll(
              snapshot,
              ProjectModel.fromFirestore,
              'project',
            ).where((p) => category == null || p.category == category).toList()
            ..sort((a, b) {
              final byStatus = _statusRank(
                a.status,
              ).compareTo(_statusRank(b.status));
              if (byStatus != 0) return byStatus;
              final byDeadline = a.applicationDeadline.compareTo(
                b.applicationDeadline,
              );
              if (byDeadline != 0) return byDeadline;
              return a.title.compareTo(b.title);
            });
      return List.unmodifiable(projects);
    });
  }

  @override
  Stream<List<Event>> watchUpcomingEvents({EventCategory? category}) {
    final startOfToday = DateTime.now().startOfDay;
    return _events
        .where(
          'eventDate',
          isGreaterThanOrEqualTo: Timestamp.fromDate(startOfToday),
        )
        .orderBy('eventDate')
        .snapshots()
        .map((snapshot) {
          final events = _parseAll(snapshot, EventModel.fromFirestore, 'event')
              .where(
                (e) =>
                    e.isUpcoming() &&
                    (category == null || e.category == category),
              )
              .toList(growable: false);
          return events;
        });
  }

  @override
  Future<Either<Failure, Project>> getProject(String id) async {
    try {
      final doc = await _projects.doc(id).get();
      if (!doc.exists) {
        return const Left(
          NotFoundFailure('This project is no longer available.'),
        );
      }
      return Right(ProjectModel.fromFirestore(doc));
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'getProject'));
    }
  }

  @override
  Future<Either<Failure, Event>> getEvent(String id) async {
    try {
      final doc = await _events.doc(id).get();
      if (!doc.exists) {
        return const Left(
          NotFoundFailure('This event is no longer available.'),
        );
      }
      return Right(EventModel.fromFirestore(doc));
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'getEvent'));
    }
  }

  @override
  Stream<Project> watchProject(String id) {
    return _projects.doc(id).snapshots().map((doc) {
      if (!doc.exists) {
        throw const NotFoundFailure('This project is no longer available.');
      }
      return ProjectModel.fromFirestore(doc);
    });
  }

  @override
  Stream<Event> watchEvent(String id) {
    return _events.doc(id).snapshots().map((doc) {
      if (!doc.exists) {
        throw const NotFoundFailure('This event is no longer available.');
      }
      return EventModel.fromFirestore(doc);
    });
  }

  // ───────────── Applications ─────────────

  @override
  Stream<List<Application>> watchMyApplications(String uid) {
    // Sorted in memory: a freshly written document has no resolved server
    // timestamp yet and would drop out of an `orderBy('appliedAt')` query.
    return _applications(uid).snapshots().map((snapshot) {
      final items = _parseAll(
        snapshot,
        ApplicationModel.fromFirestore,
        'application',
      )..sort((a, b) => b.appliedAt.compareTo(a.appliedAt));
      return List<Application>.unmodifiable(items);
    });
  }

  @override
  Stream<Application?> watchApplication(String uid, String projectId) {
    return _applications(uid)
        .doc(projectId)
        .snapshots()
        .map((doc) => doc.exists ? ApplicationModel.fromFirestore(doc) : null);
  }

  @override
  Future<Either<Failure, Application>> applyToProject({
    required AppUser applicant,
    required String projectId,
    required String message,
    required List<String> skills,
  }) async {
    try {
      final trimmedMessage = message.trim();
      if (trimmedMessage.isEmpty) {
        return const Left(
          ValidationFailure('Tell the coordinator why you want to join.'),
        );
      }
      final projectRef = _projects.doc(projectId);
      final applicationRef = _applications(applicant.uid).doc(projectId);
      final now = DateTime.now();
      final cleanSkills = skills
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toSet()
          .toList(growable: false);

      final created = await _firestore.runTransaction<ApplicationModel>((
        txn,
      ) async {
        final projectDoc = await txn.get(projectRef);
        if (!projectDoc.exists) {
          throw const NotFoundException('This project is no longer available.');
        }
        final project = ProjectModel.fromFirestore(projectDoc);
        final applicationDoc = await txn.get(applicationRef);
        final existing =
            applicationDoc.exists
                ? ApplicationModel.fromFirestore(applicationDoc)
                : null;

        final blocker = CampusRules.applyBlocker(
          project: project,
          existing: existing,
          yearOfStudy: applicant.yearOfStudy,
          department: applicant.department,
          now: now,
        );
        if (blocker != null) throw ConflictException(blocker);

        final status = CampusRules.initialStatus(project);
        final model = ApplicationModel(
          id: projectId,
          projectId: projectId,
          projectTitle: project.title,
          userId: applicant.uid,
          applicantName: applicant.nameOrEmail,
          registerNumber: applicant.registerNumber,
          message: trimmedMessage,
          skills: cleanSkills,
          status: status,
          selectionMode: project.selectionMode,
          stipend: project.stipend,
          appliedAt: now,
          updatedAt: now,
          respondedAt: status == ApplicationStatus.accepted ? now : null,
        );
        txn.set(applicationRef, model.toCreateMap());
        if (status == ApplicationStatus.accepted) {
          txn.update(projectRef, {'currentMembers': FieldValue.increment(1)});
        }
        return model;
      });

      await _notifyApplication(applicant, created);
      return Right(created);
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'applyToProject'));
    }
  }

  Future<void> _notifyApplication(
    AppUser applicant,
    Application application,
  ) async {
    if (!applicant.notificationPrefs.campusUpdates) return;
    final accepted = application.isAccepted;
    final result = await _notifications.push(
      applicant.uid,
      id: 'application_${application.projectId}_${application.status.name}',
      title:
          accepted
              ? 'You are in: ${application.projectTitle}'
              : 'Application submitted',
      body:
          accepted
              ? 'Your enrolment in ${application.projectTitle} is confirmed.'
              : 'Your application to ${application.projectTitle} is awaiting review.',
      type: NotificationType.project,
      route: _myApplicationsRoute,
      metadata: {
        'projectId': application.projectId,
        'status': application.status.name,
      },
    );
    result.fold(
      (f) => developer.log(
        'Application notification not stored: ${f.message}',
        name: _log,
      ),
      (_) {},
    );
  }

  @override
  Future<Either<Failure, void>> withdrawApplication(
    String uid,
    String projectId,
  ) async {
    try {
      final applicationRef = _applications(uid).doc(projectId);
      await _firestore.runTransaction<void>((txn) async {
        final doc = await txn.get(applicationRef);
        if (!doc.exists) {
          throw const NotFoundException('Application not found.');
        }
        final existing = ApplicationModel.fromFirestore(doc);
        if (!existing.canWithdraw) {
          throw const ConflictException(
            'Only pending applications can be withdrawn.',
          );
        }
        txn.update(applicationRef, {
          'status': ApplicationStatus.withdrawn.name,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
      return const Right(null);
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'withdrawApplication'));
    }
  }

  @override
  Future<Either<Failure, Application>> recordProjectIncome(
    String uid,
    String projectId,
  ) async {
    try {
      final applicationRef = _applications(uid).doc(projectId);
      final doc = await applicationRef.get();
      if (!doc.exists) {
        return const Left(NotFoundFailure('Application not found.'));
      }
      final application = ApplicationModel.fromFirestore(doc);

      if (application.incomeRecorded) return Right(application);
      if (!application.isAccepted) {
        return const Left(
          ConflictFailure('Only accepted applications carry a stipend.'),
        );
      }
      if (!application.stipend.isPaid) {
        return const Left(
          ConflictFailure('This project does not pay a stipend.'),
        );
      }

      final now = DateTime.now();
      final result = await _dashboard.addTransaction(
        Transaction(
          id: '',
          userId: uid,
          type: TransactionType.income,
          amount: application.stipend.amount,
          category: TransactionCategory.inHouseProject,
          title: '${application.projectTitle} stipend',
          notes: 'Stipend for ${application.projectTitle}',
          date: now,
          source: TransactionSource.projectIncome,
          sourceRefId: projectId,
        ),
      );
      // A ConflictFailure means the stipend was recorded earlier (for example
      // on a device that lost connectivity before linking it); link it now.
      final failure = result.fold<Failure?>((f) => f, (_) => null);
      if (failure != null && failure is! ConflictFailure) return Left(failure);

      final transactionId = TransactionModel.deterministicId(
        TransactionSource.projectIncome,
        projectId,
      );
      await applicationRef.set({
        'incomeTransactionId': transactionId,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final notify = await _notifications.push(
        uid,
        id: 'project_income_$projectId',
        title: 'Stipend recorded',
        body:
            '${application.stipend.amount.asCurrency} from ${application.projectTitle} '
            'was added to your income.',
        type: NotificationType.transaction,
        route: _transactionsRoute,
        metadata: {'projectId': projectId, 'transactionId': transactionId},
      );
      notify.fold(
        (f) => developer.log(
          'Income notification not stored: ${f.message}',
          name: _log,
        ),
        (_) {},
      );

      return Right(
        application.copyWith(
          incomeTransactionId: transactionId,
          updatedAt: now,
        ),
      );
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'recordProjectIncome'));
    }
  }

  // ───────────── Registrations ─────────────

  @override
  Stream<List<EventRegistration>> watchMyRegistrations(String uid) {
    return _registrations(uid).snapshots().map((snapshot) {
      final items = _parseAll(
        snapshot,
        EventRegistrationModel.fromFirestore,
        'registration',
      )..sort((a, b) {
        if (a.isActive != b.isActive) return a.isActive ? -1 : 1;
        return a.eventDate.compareTo(b.eventDate);
      });
      return List<EventRegistration>.unmodifiable(items);
    });
  }

  @override
  Stream<EventRegistration?> watchRegistration(String uid, String eventId) {
    return _registrations(uid)
        .doc(eventId)
        .snapshots()
        .map(
          (doc) =>
              doc.exists ? EventRegistrationModel.fromFirestore(doc) : null,
        );
  }

  @override
  Future<Either<Failure, EventRegistration>> registerForEvent({
    required AppUser user,
    required String eventId,
    bool recordFee = true,
  }) async {
    try {
      final uid = user.uid;
      final eventRef = _events.doc(eventId);
      final registrationRef = _registrations(uid).doc(eventId);
      final feeRef = _transactions(uid).doc(
        TransactionModel.deterministicId(TransactionSource.eventFee, eventId),
      );
      final now = DateTime.now();

      final created = await _firestore.runTransaction<EventRegistrationModel>((
        txn,
      ) async {
        // All reads happen before any write, as Firestore requires.
        final eventDoc = await txn.get(eventRef);
        if (!eventDoc.exists) {
          throw const NotFoundException('This event is no longer available.');
        }
        final event = EventModel.fromFirestore(eventDoc);
        final registrationDoc = await txn.get(registrationRef);
        final existing =
            registrationDoc.exists
                ? EventRegistrationModel.fromFirestore(registrationDoc)
                : null;
        final wantsFee = recordFee && !event.isFree;
        final feeDoc = wantsFee ? await txn.get(feeRef) : null;

        final blocker = CampusRules.registerBlocker(
          event: event,
          existing: existing,
          now: now,
        );
        if (blocker != null) throw ConflictException(blocker);

        String? feeTransactionId = existing?.feeTransactionId;
        if (wantsFee) {
          if (feeDoc != null && !feeDoc.exists) {
            final fee = Transaction(
              id: feeRef.id,
              userId: uid,
              type: TransactionType.expense,
              amount: event.entryFee,
              category: CampusRules.feeCategory(event.category),
              title: '${event.title} entry fee',
              notes: 'Entry fee for ${event.title}',
              date: now,
              source: TransactionSource.eventFee,
              sourceRefId: eventId,
            );
            txn.set(
              feeRef,
              TransactionModel.fromEntity(fee).toFirestore(isCreate: true),
            );
          }
          feeTransactionId = feeRef.id;
        }

        final model = EventRegistrationModel(
          id: eventId,
          eventId: eventId,
          eventTitle: event.title,
          eventDate: event.eventDate,
          venue: event.venue,
          userId: uid,
          registeredAt: now,
          entryFee: event.entryFee,
          feeTransactionId: feeTransactionId,
          status: RegistrationStatus.registered,
        );
        txn.set(registrationRef, model.toCreateMap());
        txn.update(eventRef, {'currentParticipants': FieldValue.increment(1)});
        return model;
      });

      if (user.notificationPrefs.campusUpdates) {
        final notify = await _notifications.push(
          uid,
          id: 'registration_$eventId',
          title: 'Registration confirmed',
          body:
              '${created.eventTitle} on ${created.eventDate.formatted} at ${created.venue}.',
          type: NotificationType.event,
          route: '/campus/event/$eventId',
          metadata: {'eventId': eventId},
        );
        notify.fold(
          (f) => developer.log(
            'Registration notification not stored: ${f.message}',
            name: _log,
          ),
          (_) {},
        );
      }
      return Right(created);
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'registerForEvent'));
    }
  }

  @override
  Future<Either<Failure, void>> cancelRegistration(
    String uid,
    String eventId,
  ) async {
    try {
      final eventRef = _events.doc(eventId);
      final registrationRef = _registrations(uid).doc(eventId);
      final now = DateTime.now();
      await _firestore.runTransaction<void>((txn) async {
        final registrationDoc = await txn.get(registrationRef);
        final existing =
            registrationDoc.exists
                ? EventRegistrationModel.fromFirestore(registrationDoc)
                : null;
        final eventDoc = await txn.get(eventRef);

        final blocker = CampusRules.cancelBlocker(existing: existing, now: now);
        if (blocker != null) throw ConflictException(blocker);

        txn.update(registrationRef, {
          'status': RegistrationStatus.cancelled.name,
        });
        if (eventDoc.exists) {
          final event = EventModel.fromFirestore(eventDoc);
          if (event.currentParticipants > 0) {
            txn.update(eventRef, {
              'currentParticipants': FieldValue.increment(-1),
            });
          }
        }
      });
      return const Right(null);
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'cancelRegistration'));
    }
  }
}
