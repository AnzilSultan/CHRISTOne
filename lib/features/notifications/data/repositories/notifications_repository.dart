import 'package:christone/core/constants/firestore_paths.dart';
import 'package:christone/core/errors/failures.dart';
import 'package:christone/features/notifications/data/models/app_notification_model.dart';
import 'package:christone/features/notifications/domain/entities/app_notification.dart';
import 'package:christone/features/notifications/domain/repositories/notifications_repository_interface.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';

class NotificationsRepository implements INotificationsRepository {
  final FirebaseFirestore _firestore;

  NotificationsRepository(this._firestore);

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      _firestore.collection(FirestorePaths.userNotifications(uid));

  @override
  Stream<List<AppNotification>> watchNotifications(String uid, {int limit = 100}) {
    return _collection(uid)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map(AppNotificationModel.fromFirestore)
            .toList(growable: false));
  }

  @override
  Future<Either<Failure, void>> push(
    String uid, {
    required String id,
    required String title,
    required String body,
    required NotificationType type,
    String? route,
    Map<String, dynamic> metadata = const {},
  }) async {
    try {
      final ref = _collection(uid).doc(id);
      await _firestore.runTransaction((txn) async {
        final existing = await txn.get(ref);
        if (existing.exists) return;
        txn.set(
          ref,
          AppNotificationModel.createMap(
            id: id,
            title: title,
            body: body,
            type: type,
            route: route,
            metadata: metadata,
          ),
        );
      });
      return const Right(null);
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'pushNotification'));
    }
  }

  @override
  Future<Either<Failure, void>> markRead(String uid, String id) async {
    try {
      await _collection(uid).doc(id).set({'isRead': true}, SetOptions(merge: true));
      return const Right(null);
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'markNotificationRead'));
    }
  }

  @override
  Future<Either<Failure, void>> markAllRead(String uid) async {
    try {
      final unread = await _collection(uid).where('isRead', isEqualTo: false).get();
      if (unread.docs.isEmpty) return const Right(null);
      final batch = _firestore.batch();
      for (final doc in unread.docs) {
        batch.set(doc.reference, {'isRead': true}, SetOptions(merge: true));
      }
      await batch.commit();
      return const Right(null);
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'markAllNotificationsRead'));
    }
  }

  @override
  Future<Either<Failure, void>> delete(String uid, String id) async {
    try {
      await _collection(uid).doc(id).delete();
      return const Right(null);
    } catch (e, st) {
      return Left(mapErrorToFailure(e, st, 'deleteNotification'));
    }
  }
}
