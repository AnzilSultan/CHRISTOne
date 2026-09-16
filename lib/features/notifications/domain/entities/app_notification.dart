enum NotificationType {
  budget,
  meal,
  project,
  event,
  transaction,
  general;

  static NotificationType parse(String? raw) {
    return NotificationType.values.firstWhere(
      (t) => t.name == raw,
      orElse: () => NotificationType.general,
    );
  }
}

/// A persisted in-app notification at users/{uid}/notifications/{id}.
class AppNotification {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime createdAt;
  final bool isRead;
  final String? route;
  final Map<String, dynamic> metadata;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.route,
    this.metadata = const {},
  });

  AppNotification copyWith({
    String? id,
    String? title,
    String? body,
    NotificationType? type,
    DateTime? createdAt,
    bool? isRead,
    String? route,
    Map<String, dynamic>? metadata,
  }) {
    return AppNotification(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      route: route ?? this.route,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppNotification &&
          other.id == id &&
          other.title == title &&
          other.body == body &&
          other.type == type &&
          other.createdAt == createdAt &&
          other.isRead == isRead &&
          other.route == route;

  @override
  int get hashCode => Object.hash(id, title, body, type, createdAt, isRead, route);
}
