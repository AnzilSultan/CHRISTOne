import 'package:christone/features/campus/domain/entities/application.dart';
import 'package:christone/features/campus/domain/entities/event.dart';
import 'package:christone/features/campus/domain/entities/event_registration.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:christone/features/campus/domain/services/campus_rules.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

final DateTime now = DateTime(2026, 9, 17, 10, 30);

Project buildProject({
  Eligibility eligibility = const Eligibility(),
  int teamSize = 5,
  int currentMembers = 0,
  ProjectStatus status = ProjectStatus.open,
  SelectionMode selectionMode = SelectionMode.review,
  DateTime? applicationDeadline,
  Stipend stipend = Stipend.none,
}) {
  return Project(
    id: 'project_test',
    title: 'Test project',
    description: 'A project used in tests',
    department: 'Computer Science',
    category: ProjectCategory.technical,
    requiredSkills: const ['Flutter'],
    eligibility: eligibility,
    teamSize: teamSize,
    currentMembers: currentMembers,
    startDate: now.add(const Duration(days: 10)),
    applicationDeadline:
        applicationDeadline ?? now.add(const Duration(days: 5)),
    status: status,
    selectionMode: selectionMode,
    stipend: stipend,
    coordinatorName: 'Coordinator',
    coordinatorEmail: 'coordinator@example.com',
  );
}

Application buildApplication(
  ApplicationStatus status, {
  Stipend stipend = Stipend.none,
  String? incomeId,
}) {
  return Application(
    id: 'project_test',
    projectId: 'project_test',
    projectTitle: 'Test project',
    userId: 'uid',
    applicantName: 'Student',
    message: 'Hello',
    skills: const [],
    status: status,
    selectionMode: SelectionMode.review,
    stipend: stipend,
    appliedAt: now,
    incomeTransactionId: incomeId,
  );
}

Event buildEvent({
  DateTime? eventDate,
  int? maxParticipants,
  int currentParticipants = 0,
  bool isRegistrationOpen = true,
  DateTime? registrationDeadline,
  double entryFee = 0,
  EventCategory category = EventCategory.workshop,
}) {
  return Event(
    id: 'event_test',
    title: 'Test event',
    description: 'An event used in tests',
    organizer: 'Organizer',
    category: category,
    eventDate: eventDate ?? now.add(const Duration(days: 3)),
    timeLabel: '10:00 AM - 1:00 PM',
    venue: 'Hall',
    campus: 'Central Campus',
    maxParticipants: maxParticipants,
    currentParticipants: currentParticipants,
    entryFee: entryFee,
    isRegistrationOpen: isRegistrationOpen,
    registrationDeadline: registrationDeadline,
    isCommunityLunch: category == EventCategory.communityLunch,
  );
}

EventRegistration buildRegistration({
  RegistrationStatus status = RegistrationStatus.registered,
  DateTime? eventDate,
}) {
  return EventRegistration(
    id: 'event_test',
    eventId: 'event_test',
    eventTitle: 'Test event',
    eventDate: eventDate ?? now.add(const Duration(days: 3)),
    venue: 'Hall',
    userId: 'uid',
    registeredAt: now,
    entryFee: 0,
    status: status,
  );
}

void main() {
  group('Eligibility.evaluate', () {
    test('open eligibility accepts anyone, even with an empty profile', () {
      const eligibility = Eligibility();
      expect(
        eligibility.evaluate(yearOfStudy: null, department: null).isEligible,
        isTrue,
      );
      expect(eligibility.isOpenToAllYears, isTrue);
      expect(eligibility.isOpenToAllDepartments, isTrue);
    });

    test('year window is inclusive on both ends', () {
      const eligibility = Eligibility(minYear: 2, maxYear: 4);
      expect(
        eligibility.evaluate(yearOfStudy: 1, department: 'Arts').isEligible,
        isFalse,
      );
      expect(
        eligibility.evaluate(yearOfStudy: 2, department: 'Arts').isEligible,
        isTrue,
      );
      expect(
        eligibility.evaluate(yearOfStudy: 4, department: 'Arts').isEligible,
        isTrue,
      );
      final tooSenior = eligibility.evaluate(
        yearOfStudy: 5,
        department: 'Arts',
      );
      expect(tooSenior.isEligible, isFalse);
      expect(tooSenior.reason, contains('years 2 to 4'));
    });

    test('a missing year is reported when the project restricts years', () {
      const eligibility = Eligibility(minYear: 3);
      final result = eligibility.evaluate(yearOfStudy: null, department: 'Law');
      expect(result.isEligible, isFalse);
      expect(result.reason, contains('year of study'));
    });

    test(
      'department list is matched case-insensitively and ignores padding',
      () {
        const eligibility = Eligibility(
          departments: ['Computer Science', 'Data Science'],
        );
        expect(
          eligibility
              .evaluate(yearOfStudy: 1, department: 'computer science ')
              .isEligible,
          isTrue,
        );
        final other = eligibility.evaluate(yearOfStudy: 1, department: 'Law');
        expect(other.isEligible, isFalse);
        expect(other.reason, contains('Computer Science, Data Science'));
      },
    );

    test(
      'a missing department is reported when departments are restricted',
      () {
        const eligibility = Eligibility(departments: ['Law']);
        final result = eligibility.evaluate(yearOfStudy: 2, department: '');
        expect(result.isEligible, isFalse);
        expect(result.reason, contains('department'));
      },
    );

    test('summary describes the window in plain words', () {
      expect(const Eligibility().summary, 'All years / All departments');
      expect(
        const Eligibility(minYear: 2).summary,
        startsWith('Year 2 and above'),
      );
      expect(
        const Eligibility(minYear: 3, maxYear: 3).summary,
        startsWith('Year 3 only'),
      );
      expect(
        const Eligibility(minYear: 2, maxYear: 4, departments: ['Law']).summary,
        'Years 2-4 / Law',
      );
    });
  });

  group('Project application rules', () {
    test('deadline and status decide whether applications are accepted', () {
      expect(buildProject().acceptsApplications(now), isTrue);
      expect(buildProject().deadlinePassed(now), isFalse);

      final expired = buildProject(
        applicationDeadline: now.subtract(const Duration(minutes: 1)),
      );
      expect(expired.deadlinePassed(now), isTrue);
      expect(expired.applicationBlocker(now), contains('deadline'));

      final closed = buildProject(status: ProjectStatus.closed);
      expect(closed.isOpen, isFalse);
      expect(closed.applicationBlocker(now), contains('closed'));

      final running = buildProject(status: ProjectStatus.inProgress);
      expect(running.applicationBlocker(now), contains('in progress'));
    });

    test('seatsLeft never goes negative and full instant projects block', () {
      final over = buildProject(
        teamSize: 3,
        currentMembers: 5,
        selectionMode: SelectionMode.instant,
      );
      expect(over.seatsLeft, 0);
      expect(over.isFull, isTrue);
      expect(over.applicationBlocker(now), contains('seats'));

      final fullReview = buildProject(teamSize: 3, currentMembers: 3);
      expect(fullReview.isFull, isTrue);
      expect(
        fullReview.acceptsApplications(now),
        isTrue,
        reason: 'reviewed projects keep a waitlist',
      );
    });

    test('initial status follows the selection mode', () {
      expect(
        CampusRules.initialStatus(buildProject()),
        ApplicationStatus.pending,
      );
      expect(
        CampusRules.initialStatus(
          buildProject(selectionMode: SelectionMode.instant),
        ),
        ApplicationStatus.accepted,
      );
    });

    test(
      'applyBlocker refuses active applications but allows re-apply after withdrawal',
      () {
        final project = buildProject();
        String? blocker(Application? existing) => CampusRules.applyBlocker(
          project: project,
          existing: existing,
          yearOfStudy: 2,
          department: 'Computer Science',
          now: now,
        );

        expect(blocker(null), isNull);
        expect(
          blocker(buildApplication(ApplicationStatus.pending)),
          contains('already applied'),
        );
        expect(
          blocker(buildApplication(ApplicationStatus.accepted)),
          contains('already a member'),
        );
        expect(
          blocker(buildApplication(ApplicationStatus.rejected)),
          contains('not selected'),
        );
        expect(blocker(buildApplication(ApplicationStatus.withdrawn)), isNull);
      },
    );

    test('applyBlocker surfaces eligibility reasons after project checks', () {
      final project = buildProject(
        eligibility: const Eligibility(minYear: 3, departments: ['Law']),
      );
      final blocker = CampusRules.applyBlocker(
        project: project,
        existing: null,
        yearOfStudy: 1,
        department: 'Law',
        now: now,
      );
      expect(blocker, contains('year 3'));
    });

    test('application lifecycle flags', () {
      final pending = buildApplication(ApplicationStatus.pending);
      expect(pending.canWithdraw, isTrue);
      expect(pending.isActive, isTrue);

      final withdrawn = buildApplication(ApplicationStatus.withdrawn);
      expect(withdrawn.canWithdraw, isFalse);
      expect(withdrawn.isActive, isFalse);

      const paid = Stipend(amount: 3000, type: StipendType.monthly);
      expect(
        buildApplication(
          ApplicationStatus.accepted,
          stipend: paid,
        ).canRecordIncome,
        isTrue,
      );
      expect(
        buildApplication(
          ApplicationStatus.pending,
          stipend: paid,
        ).canRecordIncome,
        isFalse,
      );
      expect(
        buildApplication(ApplicationStatus.accepted).canRecordIncome,
        isFalse,
      );
      final recorded = buildApplication(
        ApplicationStatus.accepted,
        stipend: paid,
        incomeId: 'projectIncome_project_test',
      );
      expect(recorded.incomeRecorded, isTrue);
      expect(recorded.canRecordIncome, isFalse);
    });
  });

  group('Event registration rules', () {
    test('an event later today is still upcoming; yesterday is not', () {
      final laterToday = buildEvent(eventDate: DateTime(2026, 9, 17, 8));
      expect(laterToday.isUpcoming(now), isTrue);
      final yesterday = buildEvent(eventDate: DateTime(2026, 9, 16, 23, 59));
      expect(yesterday.isUpcoming(now), isFalse);
      expect(
        yesterday.registrationBlocker(now),
        contains('already taken place'),
      );
    });

    test('capacity is respected only when a limit exists', () {
      final unlimited = buildEvent(
        maxParticipants: null,
        currentParticipants: 999,
      );
      expect(unlimited.isFull, isFalse);
      expect(unlimited.seatsLeft, isNull);
      expect(unlimited.canRegister(now), isTrue);

      final full = buildEvent(maxParticipants: 10, currentParticipants: 10);
      expect(full.isFull, isTrue);
      expect(full.seatsLeft, 0);
      expect(full.registrationBlocker(now), contains('full'));

      final open = buildEvent(maxParticipants: 10, currentParticipants: 7);
      expect(open.seatsLeft, 3);
      expect(open.canRegister(now), isTrue);
    });

    test('closed registration and passed deadlines block', () {
      expect(
        buildEvent(isRegistrationOpen: false).registrationBlocker(now),
        contains('closed'),
      );
      final late = buildEvent(
        registrationDeadline: now.subtract(const Duration(hours: 1)),
      );
      expect(late.deadlinePassed(now), isTrue);
      expect(late.registrationBlocker(now), contains('deadline'));
      final early = buildEvent(
        registrationDeadline: now.add(const Duration(hours: 1)),
      );
      expect(early.canRegister(now), isTrue);
    });

    test(
      'registerBlocker rejects an active registration but not a cancelled one',
      () {
        final event = buildEvent();
        expect(
          CampusRules.registerBlocker(
            event: event,
            existing: buildRegistration(),
            now: now,
          ),
          contains('already registered'),
        );
        expect(
          CampusRules.registerBlocker(
            event: event,
            existing: buildRegistration(status: RegistrationStatus.cancelled),
            now: now,
          ),
          isNull,
        );
        expect(
          CampusRules.registerBlocker(event: event, existing: null, now: now),
          isNull,
        );
      },
    );

    test(
      'cancelBlocker requires an active registration for a future event',
      () {
        expect(
          CampusRules.cancelBlocker(existing: null, now: now),
          contains('not registered'),
        );
        expect(
          CampusRules.cancelBlocker(
            existing: buildRegistration(status: RegistrationStatus.cancelled),
            now: now,
          ),
          contains('not registered'),
        );
        expect(
          CampusRules.cancelBlocker(
            existing: buildRegistration(
              eventDate: now.subtract(const Duration(days: 1)),
            ),
            now: now,
          ),
          contains('past events'),
        );
        expect(
          CampusRules.cancelBlocker(existing: buildRegistration(), now: now),
          isNull,
        );
      },
    );

    test('fee category depends on the event category', () {
      expect(
        CampusRules.feeCategory(EventCategory.cultural),
        TransactionCategory.entertainment,
      );
      expect(
        CampusRules.feeCategory(EventCategory.sports),
        TransactionCategory.entertainment,
      );
      expect(
        CampusRules.feeCategory(EventCategory.communityLunch),
        TransactionCategory.entertainment,
      );
      expect(
        CampusRules.feeCategory(EventCategory.workshop),
        TransactionCategory.academics,
      );
      expect(
        CampusRules.feeCategory(EventCategory.seminar),
        TransactionCategory.academics,
      );
      expect(
        CampusRules.feeCategory(EventCategory.hackathon),
        TransactionCategory.academics,
      );
    });

    test(
      'free events have no fee and community lunches are excluded from filters',
      () {
        expect(buildEvent().isFree, isTrue);
        expect(buildEvent(entryFee: 150).isFree, isFalse);
        expect(
          EventCategory.filterable,
          isNot(contains(EventCategory.communityLunch)),
        );
        expect(
          EventCategory.filterable.length,
          EventCategory.values.length - 1,
        );
      },
    );
  });
}
