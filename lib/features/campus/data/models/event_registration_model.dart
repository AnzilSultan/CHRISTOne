import 'package:christone/features/campus/data/models/firestore_parsing.dart';
import 'package:christone/features/campus/domain/entities/event_registration.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EventRegistrationModel extends EventRegistration {
  const EventRegistrationModel({
    required super.id,
    required super.eventId,
    required super.eventTitle,
    required super.eventDate,
    required super.venue,
    required super.userId,
    required super.registeredAt,
    required super.entryFee,
    super.feeTransactionId,
    required super.status,
  });

  /// Throws [FormatException] when the registration has no event date (the
  /// UI cannot place it in time); everything else has a safe default.
  factory EventRegistrationModel.fromMap(
    String id,
    Map<String, dynamic>? data,
  ) {
    final map = data ?? const <String, dynamic>{};
    final eventDate = FirestoreParsing.date(map['eventDate']);
    if (eventDate == null) {
      throw FormatException('Malformed registration $id');
    }
    final eventId = FirestoreParsing.string(map['eventId'], id);
    final entryFee = FirestoreParsing.decimal(map['entryFee']);
    return EventRegistrationModel(
      id: id,
      eventId: eventId.isEmpty ? id : eventId,
      eventTitle: FirestoreParsing.string(map['eventTitle'], 'Event'),
      eventDate: eventDate,
      venue: FirestoreParsing.string(map['venue']),
      userId: FirestoreParsing.string(map['userId']),
      registeredAt:
          FirestoreParsing.date(map['registeredAt']) ?? DateTime.now(),
      entryFee: entryFee < 0 ? 0 : entryFee,
      feeTransactionId: FirestoreParsing.optionalString(
        map['feeTransactionId'],
      ),
      status: RegistrationStatus.parse(map['status'] as String?),
    );
  }

  factory EventRegistrationModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) => EventRegistrationModel.fromMap(doc.id, doc.data());

  factory EventRegistrationModel.fromEntity(EventRegistration registration) =>
      EventRegistrationModel(
        id: registration.id,
        eventId: registration.eventId,
        eventTitle: registration.eventTitle,
        eventDate: registration.eventDate,
        venue: registration.venue,
        userId: registration.userId,
        registeredAt: registration.registeredAt,
        entryFee: registration.entryFee,
        feeTransactionId: registration.feeTransactionId,
        status: registration.status,
      );

  /// Full document for a new registration; `registeredAt` is server-assigned.
  Map<String, dynamic> toCreateMap() => {
    'id': id,
    'eventId': eventId,
    'eventTitle': eventTitle,
    'eventDate': Timestamp.fromDate(eventDate),
    'venue': venue,
    'userId': userId,
    'registeredAt': FieldValue.serverTimestamp(),
    'entryFee': entryFee,
    'feeTransactionId': feeTransactionId,
    'status': status.name,
  };
}
