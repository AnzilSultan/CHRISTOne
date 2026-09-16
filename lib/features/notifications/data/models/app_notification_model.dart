import 'package:christone/features/notifications/domain/entities/app_notification.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotificationModel extends AppNotification {
  const AppNotificationModel({
    required super.id,
    required super.title,
    required super.body,
    required super.type,
    required super.createdAt,
    super.isRead,
    super.route,
    super.metadata,
  });

  factory AppNotificationModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? const <String, dynamic>{};
    final createdAt = data['createdAt'];
    return AppNotificationModel(
      id: doc.id,
      title: data['title'] as String? ?? '',
      body: data['body'] as String? ?? '',
      type: NotificationType.parse(data['type'] as String?),
      // A freshly written doc can surface locally before the server timestamp
      // resolves; treat that as "now" rather than dropping it.
      createdAt: createdAt is Timestamp ? createdAt.toDate() : DateTime.now(),
      isRead: data['isRead'] as bool? ?? false,
      route: data['route'] as String?,
      metadata: (data['metadata'] as Map?)?.cast<String, dynamic>() ?? const {},
    );
  }

  static Map<String, dynamic> createMap({
    required String id,
    required String title,
    required String body,
    required NotificationType type,
    String? route,
    Map<String, dynamic> metadata = const {},
  }) {
    return {
      'id': id,
      'title': title,
      'body': body,
      'type': type.name,
      'route': route,
      'metadata': metadata,
      'isRead': false,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
