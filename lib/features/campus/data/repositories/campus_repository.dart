import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import 'package:christone/core/errors/failures.dart';
import 'package:christone/core/constants/firestore_paths.dart';
import 'package:christone/features/campus/domain/entities/project.dart';
import 'package:christone/features/campus/domain/entities/event.dart';
import 'package:christone/features/campus/domain/entities/application.dart';
import 'package:christone/features/campus/domain/repositories/campus_repository_interface.dart';
import '../models/project_model.dart';
import '../models/event_model.dart';
import '../models/application_model.dart';

class CampusRepository implements ICampusRepository {
  final FirebaseFirestore _firestore;

  CampusRepository({FirebaseFirestore? firestore}) : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Stream<List<Project>> watchProjects({String? category}) {
    Query query = _firestore.collection(FirestorePaths.projects).orderBy('createdAt', descending: true);
    if (category != null && category.isNotEmpty && category != 'All') {
      query = query.where('category', isEqualTo: category);
    }
    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => ProjectModel.fromFirestore(doc).toEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, Project>> getProjectById(String id) async {
    try {
      final doc = await _firestore.collection(FirestorePaths.projects).doc(id).get();
      if (!doc.exists) {
        return const Left(ServerFailure('Project not found'));
      }
      return Right(ProjectModel.fromFirestore(doc).toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<Event>> watchEvents({String? category}) {
    Query query = _firestore.collection(FirestorePaths.events).orderBy('eventDate', descending: false);
    if (category != null && category.isNotEmpty && category != 'All') {
      query = query.where('category', isEqualTo: category);
    }
    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => EventModel.fromFirestore(doc).toEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, Event>> getEventById(String id) async {
    try {
      final doc = await _firestore.collection(FirestorePaths.events).doc(id).get();
      if (!doc.exists) {
        return const Left(ServerFailure('Event not found'));
      }
      return Right(EventModel.fromFirestore(doc).toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Application>> applyToProject({
    required String projectId,
    required String projectTitle,
    required String applicantId,
    required String applicantName,
    required String message,
  }) async {
    try {
      final docRef = _firestore.collection(FirestorePaths.applications).doc();
      final now = DateTime.now();
      
      final model = ApplicationModel(
        id: docRef.id,
        projectId: projectId,
        projectTitle: projectTitle,
        applicantId: applicantId,
        applicantName: applicantName,
        message: message,
        status: ApplicationStatus.pending,
        appliedAt: now,
      );

      await docRef.set(model.toFirestore());
      return Right(model.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Stream<List<Application>> watchMyApplications(String userId) {
    return _firestore
        .collection(FirestorePaths.applications)
        .where('applicantId', isEqualTo: userId)
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => ApplicationModel.fromFirestore(doc).toEntity()).toList();
    });
  }

  @override
  Future<Either<Failure, void>> cancelApplication(String userId, String applicationId) async {
    try {
      final doc = await _firestore.collection(FirestorePaths.applications).doc(applicationId).get();
      if (!doc.exists) {
        return const Left(ServerFailure('Application not found'));
      }
      
      final data = doc.data() as Map<String, dynamic>;
      if (data['applicantId'] != userId) {
        return const Left(ServerFailure('Not authorized to cancel this application'));
      }

      await _firestore.collection(FirestorePaths.applications).doc(applicationId).delete();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> registerForEvent(String eventId, String userId) async {
    try {
      final regDoc = _firestore
          .collection(FirestorePaths.events)
          .doc(eventId)
          .collection('registrations')
          .doc(userId);

      final snapshot = await regDoc.get();
      if (snapshot.exists) {
        return const Left(ServerFailure('Already registered for this event'));
      }

      await regDoc.set({
        'userId': userId,
        'registeredAt': FieldValue.serverTimestamp(),
      });

      await _firestore
          .collection(FirestorePaths.events)
          .doc(eventId)
          .update({'currentParticipants': FieldValue.increment(1)});

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<bool> isUserRegisteredForEvent(String eventId, String userId) async {
    try {
      final snapshot = await _firestore
          .collection(FirestorePaths.events)
          .doc(eventId)
          .collection('registrations')
          .doc(userId)
          .get();
      return snapshot.exists;
    } catch (_) {
      return false;
    }
  }
}
