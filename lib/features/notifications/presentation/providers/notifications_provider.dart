import 'package:christone/core/providers/firebase_providers.dart';
import 'package:christone/features/auth/presentation/providers/auth_provider.dart';
import 'package:christone/features/notifications/data/repositories/notifications_repository.dart';
import 'package:christone/features/notifications/domain/entities/app_notification.dart';
import 'package:christone/features/notifications/domain/repositories/notifications_repository_interface.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationsRepositoryProvider = Provider<INotificationsRepository>((ref) {
  return NotificationsRepository(ref.watch(firestoreProvider));
});

/// Live inbox for the signed-in user, newest first.
final notificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  final uid = ref.watch(currentUidProvider);
  if (uid == null) return Stream.value(const []);
  return ref.watch(notificationsRepositoryProvider).watchNotifications(uid);
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  return ref.watch(notificationsProvider).maybeWhen(
        data: (items) => items.where((n) => !n.isRead).length,
        orElse: () => 0,
      );
});
