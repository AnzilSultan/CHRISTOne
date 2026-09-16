import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:christone/features/campus/domain/repositories/campus_repository_interface.dart';
import 'package:christone/features/campus/data/repositories/campus_repository.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:christone/features/campus/domain/entities/event.dart';
import 'package:christone/features/campus/domain/entities/application.dart';

final campusRepositoryProvider = Provider<ICampusRepository>((ref) {
  return CampusRepository(firestore: FirebaseFirestore.instance);
});

final selectedTabProvider = StateProvider<int>((ref) => 0);

final projectCategoryProvider = StateProvider<String?>((ref) => null);
final eventCategoryProvider = StateProvider<String?>((ref) => null);
final searchQueryProvider = StateProvider<String>((ref) => '');

final projectsProvider = StreamProvider<List<Project>>((ref) {
  return ref.watch(campusRepositoryProvider).watchProjects();
});

final eventsProvider = StreamProvider<List<Event>>((ref) {
  return ref.watch(campusRepositoryProvider).watchEvents();
});

final projectsByCategoryProvider = StreamProvider.family<List<Project>, String?>((ref, category) {
  return ref.watch(campusRepositoryProvider).watchProjects(category: category);
});

final eventsByCategoryProvider = StreamProvider.family<List<Event>, String?>((ref, category) {
  return ref.watch(campusRepositoryProvider).watchEvents(category: category);
});

final myApplicationsProvider = StreamProvider.family<List<Application>, String>((ref, userId) {
  return ref.watch(campusRepositoryProvider).watchMyApplications(userId);
});

final projectDetailProvider = FutureProvider.family<Project, String>((ref, id) async {
  final result = await ref.watch(campusRepositoryProvider).getProjectById(id);
  return result.fold(
    (l) => throw Exception(l.message),
    (r) => r,
  );
});

final eventDetailProvider = FutureProvider.family<Event, String>((ref, id) async {
  final result = await ref.watch(campusRepositoryProvider).getEventById(id);
  return result.fold(
    (l) => throw Exception(l.message),
    (r) => r,
  );
});

final isEventRegisteredProvider = FutureProvider.family<bool, ({String eventId, String userId})>((ref, arg) async {
  return ref.watch(campusRepositoryProvider).isUserRegisteredForEvent(arg.eventId, arg.userId);
});

