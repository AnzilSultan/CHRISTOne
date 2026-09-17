import 'package:christone/features/campus/data/models/application_model.dart';
import 'package:christone/features/campus/data/models/event_model.dart';
import 'package:christone/features/campus/data/models/event_registration_model.dart';
import 'package:christone/features/campus/data/models/firestore_parsing.dart';
import 'package:christone/features/campus/data/models/project_model.dart';
import 'package:christone/features/campus/domain/entities/application.dart';
import 'package:christone/features/campus/domain/entities/event.dart';
import 'package:christone/features/campus/domain/entities/event_registration.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 10, 1, 9);
  final deadline = DateTime(2026, 9, 25, 23, 59);

  group('FirestoreParsing', () {
    test('reads dates from Timestamp, DateTime and ISO strings', () {
      expect(FirestoreParsing.date(Timestamp.fromDate(start)), start);
      expect(FirestoreParsing.date(start), start);
      expect(FirestoreParsing.date('2026-10-01T09:00:00.000'), start);
      expect(FirestoreParsing.date('not a date'), isNull);
      expect(FirestoreParsing.date(42), isNull);
    });

    test('numbers and strings fall back instead of throwing', () {
      expect(FirestoreParsing.integer(3.0), 3);
      expect(FirestoreParsing.integer('3'), 0);
      expect(FirestoreParsing.integer(double.nan, 7), 7);
      expect(FirestoreParsing.decimal(150), 150.0);
      expect(FirestoreParsing.decimal(null, 1.5), 1.5);
      expect(FirestoreParsing.string('  padded '), 'padded');
      expect(FirestoreParsing.optionalString('   '), isNull);
      expect(FirestoreParsing.stringList(['a', ' ', 2, 'b ']), ['a', 'b']);
      expect(FirestoreParsing.stringList('nope'), isEmpty);
      expect(FirestoreParsing.map({'k': 1}), {'k': 1});
      expect(FirestoreParsing.map(<Object, Object>{'k': 1}), {'k': 1});
      expect(FirestoreParsing.map('x'), isNull);
    });
  });

  group('ProjectModel', () {
    final project = ProjectModel(
      id: 'project_campus_navigation',
      title: 'Campus Navigation App',
      description: 'Wayfinding app',
      department: 'Computer Science',
      category: ProjectCategory.technical,
      requiredSkills: const ['Flutter', 'Firebase'],
      eligibility: const Eligibility(
        minYear: 2,
        maxYear: 4,
        departments: ['Computer Science'],
        description: 'CS students only',
      ),
      teamSize: 6,
      currentMembers: 2,
      startDate: start,
      endDate: DateTime(2027, 1, 31),
      applicationDeadline: deadline,
      status: ProjectStatus.open,
      selectionMode: SelectionMode.review,
      stipend: const Stipend(amount: 3000, type: StipendType.monthly),
      coordinatorName: 'Dr. Meera Nair',
      coordinatorEmail: 'meera@example.com',
      createdAt: DateTime(2026, 9, 1),
    );

    test('round-trips through toFirestore and fromMap', () {
      final map = project.toFirestore();
      expect(map['startDate'], isA<Timestamp>());
      expect(map['category'], 'technical');
      expect(map['stipend'], {'amount': 3000.0, 'type': 'monthly'});
      final parsed = ProjectModel.fromMap(project.id, map);
      expect(parsed, equals(project));
      expect(parsed.eligibility, project.eligibility);
      expect(parsed.stipend, project.stipend);
    });

    test('fromEntity keeps every field', () {
      expect(ProjectModel.fromEntity(project), equals(project));
    });

    test('fills defaults for missing optional fields', () {
      final parsed = ProjectModel.fromMap('p', {
        'title': 'Bare project',
        'category': 'social',
        'startDate': Timestamp.fromDate(start),
      });
      expect(parsed.description, '');
      expect(parsed.requiredSkills, isEmpty);
      expect(parsed.eligibility, const Eligibility());
      expect(parsed.teamSize, 0);
      expect(parsed.currentMembers, 0);
      expect(
        parsed.applicationDeadline,
        start,
        reason: 'deadline defaults to the start date',
      );
      expect(
        parsed.status,
        ProjectStatus.closed,
        reason: 'unknown status is treated as closed',
      );
      expect(parsed.selectionMode, SelectionMode.review);
      expect(parsed.stipend, Stipend.none);
      expect(parsed.endDate, isNull);
      expect(parsed.createdAt, isNull);
    });

    test('rejects documents without a title, start date or known category', () {
      expect(() => ProjectModel.fromMap('p', null), throwsFormatException);
      expect(
        () =>
            ProjectModel.fromMap('p', {'title': 'x', 'category': 'technical'}),
        throwsFormatException,
      );
      expect(
        () => ProjectModel.fromMap('p', {
          'title': 'x',
          'category': 'unknown',
          'startDate': Timestamp.fromDate(start),
        }),
        throwsFormatException,
      );
    });

    test('Stipend and Eligibility parse tolerantly', () {
      expect(Stipend.fromMap(null), Stipend.none);
      expect(Stipend.fromMap({'amount': -5, 'type': 'monthly'}), Stipend.none);
      expect(Stipend.fromMap({'amount': 500, 'type': 'none'}), Stipend.none);
      expect(Stipend.fromMap({'amount': 500, 'type': 'bogus'}), Stipend.none);
      expect(
        Stipend.fromMap({'amount': 500, 'type': 'oneTime'}),
        const Stipend(amount: 500, type: StipendType.oneTime),
      );

      final eligibility = Eligibility.fromMap({
        'minYear': 0,
        'maxYear': 'four',
        'departments': ['Law', '', 3],
        'description': null,
      });
      expect(eligibility.minYear, 1);
      expect(eligibility.maxYear, isNull);
      expect(eligibility.departments, ['Law']);
      expect(eligibility.description, '');
    });
  });

  group('EventModel', () {
    final event = EventModel(
      id: 'event_flutter_workshop',
      title: 'Flutter Workshop',
      description: 'Hands-on session',
      organizer: 'CS Department',
      category: EventCategory.workshop,
      eventDate: start,
      endDate: null,
      timeLabel: '10:00 AM - 1:00 PM',
      venue: 'Lab 3',
      campus: 'Central Campus',
      maxParticipants: 40,
      currentParticipants: 27,
      entryFee: 150,
      isRegistrationOpen: true,
      registrationDeadline: deadline,
      isCommunityLunch: false,
      imageUrl: null,
      createdAt: DateTime(2026, 9, 1),
    );

    test('round-trips through toFirestore and fromMap', () {
      final parsed = EventModel.fromMap(event.id, event.toFirestore());
      expect(parsed, equals(event));
      expect(EventModel.fromEntity(event), equals(event));
    });

    test('normalises capacity, fee and community lunch flag', () {
      final parsed = EventModel.fromMap('e', {
        'title': 'Lunch',
        'category': 'communityLunch',
        'eventDate': Timestamp.fromDate(start),
        'maxParticipants': 0,
        'entryFee': -20,
        'imageUrl': '',
      });
      expect(parsed.maxParticipants, isNull);
      expect(parsed.hasCapacityLimit, isFalse);
      expect(parsed.entryFee, 0);
      expect(parsed.isFree, isTrue);
      expect(
        parsed.isCommunityLunch,
        isTrue,
        reason: 'category implies the flag',
      );
      expect(
        parsed.isRegistrationOpen,
        isFalse,
        reason: 'missing flag defaults to closed',
      );
      expect(parsed.imageUrl, isNull);
    });

    test('rejects documents without a title, date or known category', () {
      expect(() => EventModel.fromMap('e', {}), throwsFormatException);
      expect(
        () => EventModel.fromMap('e', {'title': 'x', 'category': 'workshop'}),
        throwsFormatException,
      );
      expect(
        () => EventModel.fromMap('e', {
          'title': 'x',
          'category': 'party',
          'eventDate': Timestamp.fromDate(start),
        }),
        throwsFormatException,
      );
    });
  });

  group('ApplicationModel', () {
    final application = ApplicationModel(
      id: 'project_campus_navigation',
      projectId: 'project_campus_navigation',
      projectTitle: 'Campus Navigation App',
      userId: 'uid_1',
      applicantName: 'Student',
      registerNumber: '2360123',
      message: 'I would love to join.',
      skills: const ['Flutter'],
      status: ApplicationStatus.accepted,
      selectionMode: SelectionMode.instant,
      stipend: const Stipend(amount: 3000, type: StipendType.monthly),
      appliedAt: start,
      updatedAt: start,
      respondedAt: start,
      incomeTransactionId: 'projectIncome_project_campus_navigation',
    );

    test('parses a stored document back into the same entity', () {
      final parsed = ApplicationModel.fromMap(application.id, {
        'projectId': application.projectId,
        'projectTitle': application.projectTitle,
        'userId': application.userId,
        'applicantName': application.applicantName,
        'registerNumber': application.registerNumber,
        'message': application.message,
        'skills': application.skills,
        'status': 'accepted',
        'selectionMode': 'instant',
        'stipend': application.stipend.toMap(),
        'appliedAt': Timestamp.fromDate(start),
        'updatedAt': Timestamp.fromDate(start),
        'respondedAt': Timestamp.fromDate(start),
        'incomeTransactionId': application.incomeTransactionId,
      });
      expect(parsed, equals(application));
      expect(ApplicationModel.fromEntity(application), equals(application));
    });

    test(
      'toCreateMap uses server timestamps and nulls respondedAt for pending',
      () {
        final pending = ApplicationModel(
          id: 'p',
          projectId: 'p',
          projectTitle: 'P',
          userId: 'u',
          applicantName: 'S',
          message: 'm',
          skills: const [],
          status: ApplicationStatus.pending,
          selectionMode: SelectionMode.review,
          stipend: Stipend.none,
          appliedAt: start,
        );
        final map = pending.toCreateMap();
        expect(map['id'], 'p');
        expect(map['status'], 'pending');
        expect(map['appliedAt'], isA<FieldValue>());
        expect(map['updatedAt'], isA<FieldValue>());
        expect(map['respondedAt'], isNull);
        expect(map['incomeTransactionId'], isNull);
        expect(application.toCreateMap()['respondedAt'], isA<FieldValue>());
      },
    );

    test('missing fields fall back so a half-written document still shows', () {
      final parsed = ApplicationModel.fromMap('project_x', {'status': 'bogus'});
      expect(parsed.projectId, 'project_x');
      expect(parsed.projectTitle, 'Project');
      expect(parsed.status, ApplicationStatus.pending);
      expect(parsed.selectionMode, SelectionMode.review);
      expect(parsed.stipend, Stipend.none);
      expect(parsed.skills, isEmpty);
      expect(parsed.incomeTransactionId, isNull);
      expect(parsed.incomeRecorded, isFalse);
      expect(parsed.appliedAt, isNotNull);
    });
  });

  group('EventRegistrationModel', () {
    final registration = EventRegistrationModel(
      id: 'event_flutter_workshop',
      eventId: 'event_flutter_workshop',
      eventTitle: 'Flutter Workshop',
      eventDate: start,
      venue: 'Lab 3',
      userId: 'uid_1',
      registeredAt: DateTime(2026, 9, 10),
      entryFee: 150,
      feeTransactionId: 'eventFee_event_flutter_workshop',
      status: RegistrationStatus.registered,
    );

    test('parses a stored document back into the same entity', () {
      final parsed = EventRegistrationModel.fromMap(registration.id, {
        'eventId': registration.eventId,
        'eventTitle': registration.eventTitle,
        'eventDate': Timestamp.fromDate(start),
        'venue': registration.venue,
        'userId': registration.userId,
        'registeredAt': Timestamp.fromDate(DateTime(2026, 9, 10)),
        'entryFee': 150,
        'feeTransactionId': registration.feeTransactionId,
        'status': 'registered',
      });
      expect(parsed, equals(registration));
      expect(
        EventRegistrationModel.fromEntity(registration),
        equals(registration),
      );
      expect(parsed.feeRecorded, isTrue);
      expect(parsed.isPaid, isTrue);
    });

    test('toCreateMap keeps the fee link and uses a server timestamp', () {
      final map = registration.toCreateMap();
      expect(map['registeredAt'], isA<FieldValue>());
      expect(map['eventDate'], isA<Timestamp>());
      expect(map['feeTransactionId'], registration.feeTransactionId);
      expect(map['status'], 'registered');
    });

    test('requires an event date and tolerates everything else', () {
      expect(
        () => EventRegistrationModel.fromMap('e', {}),
        throwsFormatException,
      );
      final parsed = EventRegistrationModel.fromMap('event_y', {
        'eventDate': Timestamp.fromDate(start),
        'entryFee': -1,
        'status': 'unknown',
      });
      expect(parsed.eventId, 'event_y');
      expect(parsed.eventTitle, 'Event');
      expect(parsed.entryFee, 0);
      expect(parsed.status, RegistrationStatus.registered);
      expect(parsed.feeTransactionId, isNull);
      expect(parsed.isActive, isTrue);
    });
  });
}
