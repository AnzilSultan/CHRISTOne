import 'package:christone/core/errors/failures.dart';
import 'package:christone/features/notifications/domain/entities/app_notification.dart';
import 'package:dartz/dartz.dart';

abstract class INotificationsRepository {
  Stream<List<AppNotification>> watchNotifications(String uid, {int limit = 100});

  /// Creates a notification once. Calling it again with the same [id] is a
  /// no-op, which is what makes budget alerts and status updates idempotent.
  Future<Either<Failure, void>> push(
    String uid, {
    required String id,
    required String title,
    required String body,
    required NotificationType type,
    String? route,
    Map<String, dynamic> metadata = const {},
  });

  Future<Either<Failure, void>> markRead(String uid, String id);
  Future<Either<Failure, void>> markAllRead(String uid);
  Future<Either<Failure, void>> delete(String uid, String id);
}
