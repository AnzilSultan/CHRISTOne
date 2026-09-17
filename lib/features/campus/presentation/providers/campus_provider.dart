import 'package:christone/core/providers/firebase_providers.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/campus/data/repositories/campus_repository.dart';
import 'package:christone/features/campus/domain/entities/application.dart';
import 'package:christone/features/campus/domain/entities/event.dart';
import 'package:christone/features/campus/domain/entities/event_registration.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:christone/features/campus/domain/repositories/campus_repository_interface.dart';
import 'package:christone/features/dashboard/presentation/providers/dashboard_provider.dart';
import 'package:christone/features/notifications/presentation/providers/notifications_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final campusRepositoryProvider = Provider<ICampusRepository>((ref) {
  return CampusRepository(
    ref.watch(firestoreProvider),
    dashboardRepository: ref.watch(dashboardRepositoryProvider),
    notificationsRepository: ref.watch(notificationsRepositoryProvider),
  );
});

// ───────────────────────── Filters (Campus tab) ─────────────────────────

final projectCategoryFilterProvider = StateProvider<ProjectCategory?>(
  (ref) => null,
);
final eventCategoryFilterProvider = StateProvider<EventCategory?>(
  (ref) => null,
);
final campusSearchQueryProvider = StateProvider<String>((ref) => '');

// ───────────────────────── Public catalogue ─────────────────────────

/// Every project, live. Kept alive because Home reads it as well.
final allProjectsProvider = StreamProvider<List<Project>>((ref) {
  return ref.watch(campusRepositoryProvider).watchProjects();
});

/// Events from today onwards, soonest first, live.
final upcomingEventsProvider = StreamProvider<List<Event>>((ref) {
  return ref.watch(campusRepositoryProvider).watchUpcomingEvents();
});

bool _matches(String query, Iterable<String> haystack) {
  if (query.isEmpty) return true;
  return haystack.any((s) => s.toLowerCase().contains(query));
}

/// Projects narrowed by the selected category and search text, in memory.
final projectsProvider = Provider<AsyncValue<List<Project>>>((ref) {
  final category = ref.watch(projectCategoryFilterProvider);
  final query = ref.watch(campusSearchQueryProvider).trim().toLowerCase();
  return ref
      .watch(allProjectsProvider)
      .whenData(
        (projects) => projects
            .where((p) => category == null || p.category == category)
            .where(
              (p) => _matches(query, [
                p.title,
                p.department,
                p.description,
                ...p.requiredSkills,
              ]),
            )
            .toList(growable: false),
      );
});

/// Upcoming events narrowed by category and search text, in memory.
final filteredUpcomingEventsProvider = Provider<AsyncValue<List<Event>>>((ref) {
  final category = ref.watch(eventCategoryFilterProvider);
  final query = ref.watch(campusSearchQueryProvider).trim().toLowerCase();
  return ref
      .watch(upcomingEventsProvider)
      .whenData(
        (events) => events
            .where((e) => category == null || e.category == category)
            .where(
              (e) => _matches(query, [
                e.title,
                e.venue,
                e.organizer,
                e.description,
              ]),
            )
            .toList(growable: false),
      );
});

/// Upcoming community lunches only.
final communityLunchEventsProvider = Provider<AsyncValue<List<Event>>>((ref) {
  return ref
      .watch(upcomingEventsProvider)
      .whenData(
        (events) =>
            events.where((e) => e.isCommunityLunch).toList(growable: false),
      );
});

final projectDetailProvider = StreamProvider.autoDispose
    .family<Project, String>((ref, id) {
      return ref.watch(campusRepositoryProvider).watchProject(id);
    });

final eventDetailProvider = StreamProvider.autoDispose.family<Event, String>((
  ref,
  id,
) {
  return ref.watch(campusRepositoryProvider).watchEvent(id);
});

/// Number of projects currently accepting applications.
final openProjectsCountProvider = Provider<int>((ref) {
  return ref
      .watch(allProjectsProvider)
      .maybeWhen(
        data:
            (projects) => projects.where((p) => p.acceptsApplications()).length,
        orElse: () => 0,
      );
});

// ───────────────────────── The student's own records ─────────────────────────

final myApplicationsProvider = StreamProvider.autoDispose<List<Application>>((
  ref,
) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const <Application>[]);
  return ref.watch(campusRepositoryProvider).watchMyApplications(uid);
});

/// The signed-in student's application to one project (null when none).
final applicationForProjectProvider = StreamProvider.autoDispose
    .family<Application?, String>((ref, projectId) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return Stream.value(null);
      return ref
          .watch(campusRepositoryProvider)
          .watchApplication(uid, projectId);
    });

final myRegistrationsProvider =
    StreamProvider.autoDispose<List<EventRegistration>>((ref) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return Stream.value(const <EventRegistration>[]);
      return ref.watch(campusRepositoryProvider).watchMyRegistrations(uid);
    });

/// The signed-in student's registration for one event (null when none).
final registrationForEventProvider = StreamProvider.autoDispose
    .family<EventRegistration?, String>((ref, eventId) {
      final uid = ref.watch(currentUidProvider);
      if (uid == null) return Stream.value(null);
      return ref
          .watch(campusRepositoryProvider)
          .watchRegistration(uid, eventId);
    });

// ───────────────────────── Home ─────────────────────────

/// What Home shows from Campus: the next few events and open projects.
class CampusHighlights {
  final List<Event> upcomingEvents;
  final List<Project> openProjects;

  const CampusHighlights({
    required this.upcomingEvents,
    required this.openProjects,
  });

  bool get isEmpty => upcomingEvents.isEmpty && openProjects.isEmpty;
}

const int _homeHighlightLimit = 3;

final homeCampusHighlightsProvider = Provider<AsyncValue<CampusHighlights>>((
  ref,
) {
  final events = ref.watch(upcomingEventsProvider);
  final projects = ref.watch(allProjectsProvider);
  if (events is AsyncLoading || projects is AsyncLoading) {
    return const AsyncLoading();
  }
  final error = events.error ?? projects.error;
  if (error != null) {
    return AsyncError(
      error,
      events.stackTrace ?? projects.stackTrace ?? StackTrace.current,
    );
  }
  return AsyncData(
    CampusHighlights(
      upcomingEvents: (events.value ?? const [])
          .take(_homeHighlightLimit)
          .toList(growable: false),
      openProjects: (projects.value ?? const [])
          .where((p) => p.acceptsApplications())
          .take(_homeHighlightLimit)
          .toList(growable: false),
    ),
  );
});
