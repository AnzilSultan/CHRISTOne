import 'package:christone/features/campus/data/models/firestore_parsing.dart';
import 'package:christone/features/campus/domain/entities/event.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel extends Event {
  const EventModel({
    required super.id,
    required super.title,
    required super.description,
    required super.organizer,
    required super.category,
    required super.eventDate,
    super.endDate,
    required super.timeLabel,
    required super.venue,
    required super.campus,
    super.maxParticipants,
    required super.currentParticipants,
    required super.entryFee,
    required super.isRegistrationOpen,
    super.registrationDeadline,
    required super.isCommunityLunch,
    super.imageUrl,
    super.createdAt,
  });

  /// Throws [FormatException] when the document has no title or no event
  /// date; other fields fall back to safe defaults.
  factory EventModel.fromMap(String id, Map<String, dynamic>? data) {
    final map = data ?? const <String, dynamic>{};
    final title = FirestoreParsing.string(map['title']);
    final eventDate = FirestoreParsing.date(map['eventDate']);
    if (title.isEmpty || eventDate == null) {
      throw FormatException('Malformed event $id');
    }
    final category = EventCategory.tryParse(map['category'] as String?);
    if (category == null) {
      throw FormatException('Event $id has an unknown category');
    }
    final maxParticipants = FirestoreParsing.optionalInteger(
      map['maxParticipants'],
    );
    final entryFee = FirestoreParsing.decimal(map['entryFee']);
    return EventModel(
      id: id,
      title: title,
      description: FirestoreParsing.string(map['description']),
      organizer: FirestoreParsing.string(map['organizer']),
      category: category,
      eventDate: eventDate,
      endDate: FirestoreParsing.date(map['endDate']),
      timeLabel: FirestoreParsing.string(map['timeLabel']),
      venue: FirestoreParsing.string(map['venue']),
      campus: FirestoreParsing.string(map['campus']),
      maxParticipants:
          maxParticipants != null && maxParticipants > 0
              ? maxParticipants
              : null,
      currentParticipants: FirestoreParsing.integer(map['currentParticipants']),
      entryFee: entryFee < 0 ? 0 : entryFee,
      isRegistrationOpen: FirestoreParsing.boolean(map['isRegistrationOpen']),
      registrationDeadline: FirestoreParsing.date(map['registrationDeadline']),
      isCommunityLunch:
          FirestoreParsing.boolean(map['isCommunityLunch']) ||
          category == EventCategory.communityLunch,
      imageUrl: FirestoreParsing.optionalString(map['imageUrl']),
      createdAt: FirestoreParsing.date(map['createdAt']),
    );
  }

  factory EventModel.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) => EventModel.fromMap(doc.id, doc.data());

  factory EventModel.fromEntity(Event event) => EventModel(
    id: event.id,
    title: event.title,
    description: event.description,
    organizer: event.organizer,
    category: event.category,
    eventDate: event.eventDate,
    endDate: event.endDate,
    timeLabel: event.timeLabel,
    venue: event.venue,
    campus: event.campus,
    maxParticipants: event.maxParticipants,
    currentParticipants: event.currentParticipants,
    entryFee: event.entryFee,
    isRegistrationOpen: event.isRegistrationOpen,
    registrationDeadline: event.registrationDeadline,
    isCommunityLunch: event.isCommunityLunch,
    imageUrl: event.imageUrl,
    createdAt: event.createdAt,
  );

  Map<String, dynamic> toFirestore() => {
    'id': id,
    'title': title,
    'description': description,
    'organizer': organizer,
    'category': category.name,
    'eventDate': Timestamp.fromDate(eventDate),
    'endDate': FirestoreParsing.timestamp(endDate),
    'timeLabel': timeLabel,
    'venue': venue,
    'campus': campus,
    'maxParticipants': maxParticipants,
    'currentParticipants': currentParticipants,
    'entryFee': entryFee,
    'isRegistrationOpen': isRegistrationOpen,
    'registrationDeadline': FirestoreParsing.timestamp(registrationDeadline),
    'isCommunityLunch': isCommunityLunch,
    'imageUrl': imageUrl,
    'createdAt': FirestoreParsing.timestamp(createdAt),
  };
}
