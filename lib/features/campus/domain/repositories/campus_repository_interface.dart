import 'package:dartz/dartz.dart';
import 'package:christone/core/errors/failures.dart';
import '../entities/project.dart';
import '../entities/event.dart';
import '../entities/application.dart';

abstract class ICampusRepository {
  Stream<List<Project>> watchProjects({String? category});
  Future<Either<Failure, Project>> getProjectById(String id);
  Stream<List<Event>> watchEvents({String? category});
  Future<Either<Failure, Event>> getEventById(String id);
  Future<Either<Failure, Application>> applyToProject({
    required String projectId,
    required String projectTitle,
    required String applicantId,
    required String applicantName,
    required String message,
  });
  Stream<List<Application>> watchMyApplications(String userId);
  Future<Either<Failure, void>> cancelApplication(String userId, String applicationId);
  Future<Either<Failure, void>> registerForEvent(String eventId, String userId);
  Future<bool> isUserRegisteredForEvent(String eventId, String userId);
}
