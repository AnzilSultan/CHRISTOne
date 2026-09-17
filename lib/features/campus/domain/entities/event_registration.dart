enum RegistrationStatus {
  registered('Registered'),
  cancelled('Cancelled');

  const RegistrationStatus(this.displayName);

  final String displayName;

  static RegistrationStatus parse(String? raw) => values.firstWhere(
    (s) => s.name == raw,
    orElse: () => RegistrationStatus.registered,
  );
}

/// A student's registration for an event, stored once per event at
/// users/{uid}/registrations/{eventId}. Cancelling keeps the document (and
/// any fee expense) as history; registering again overwrites it.
class EventRegistration {
  final String id;
  final String eventId;
  final String eventTitle;
  final DateTime eventDate;
  final String venue;
  final String userId;
  final DateTime registeredAt;
  final double entryFee;
  final String? feeTransactionId;
  final RegistrationStatus status;

  const EventRegistration({
    required this.id,
    required this.eventId,
    required this.eventTitle,
    required this.eventDate,
    required this.venue,
    required this.userId,
    required this.registeredAt,
    required this.entryFee,
    this.feeTransactionId,
    required this.status,
  });

  bool get isActive => status == RegistrationStatus.registered;
  bool get isCancelled => status == RegistrationStatus.cancelled;
  bool get feeRecorded =>
      feeTransactionId != null && feeTransactionId!.isNotEmpty;
  bool get isPaid => entryFee > 0;

  /// Registered students can cancel until the event day is over.
  bool canCancel([DateTime? now]) {
    if (!isActive) return false;
    final current = now ?? DateTime.now();
    final startOfToday = DateTime(current.year, current.month, current.day);
    return !eventDate.isBefore(startOfToday);
  }

  EventRegistration copyWith({
    RegistrationStatus? status,
    String? feeTransactionId,
  }) {
    return EventRegistration(
      id: id,
      eventId: eventId,
      eventTitle: eventTitle,
      eventDate: eventDate,
      venue: venue,
      userId: userId,
      registeredAt: registeredAt,
      entryFee: entryFee,
      feeTransactionId: feeTransactionId ?? this.feeTransactionId,
      status: status ?? this.status,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventRegistration &&
          other.id == id &&
          other.eventId == eventId &&
          other.eventTitle == eventTitle &&
          other.eventDate == eventDate &&
          other.venue == venue &&
          other.userId == userId &&
          other.registeredAt == registeredAt &&
          other.entryFee == entryFee &&
          other.feeTransactionId == feeTransactionId &&
          other.status == status;

  @override
  int get hashCode => Object.hash(
    id,
    eventId,
    eventTitle,
    eventDate,
    venue,
    userId,
    registeredAt,
    entryFee,
    feeTransactionId,
    status,
  );

  @override
  String toString() => 'EventRegistration($eventId, ${status.name})';
}
