import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:christone/features/campus/domain/entities/event.dart';

class EventModel extends Event {
  const EventModel({
    required super.id,
    required super.title,
    required super.description,
    required super.organizer,
    required super.category,
    required super.eventDate,
    super.time,
    required super.venue,
    super.maxParticipants,
    required super.currentParticipants,
    super.entryFee,
    required super.isRegistrationOpen,
    super.imageUrl,
    required super.createdAt,
  });

  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EventModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      organizer: data['organizer'] ?? '',
      category: data['category'] ?? '',
      eventDate: (data['eventDate'] as Timestamp).toDate(),
      time: data['time'],
      venue: data['venue'] ?? '',
      maxParticipants: data['maxParticipants'],
      currentParticipants: data['currentParticipants'] ?? 0,
      entryFee: (data['entryFee'] as num?)?.toDouble(),
      isRegistrationOpen: data['isRegistrationOpen'] ?? true,
      imageUrl: data['imageUrl'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'organizer': organizer,
      'category': category,
      'eventDate': Timestamp.fromDate(eventDate),
      'time': time,
      'venue': venue,
      'maxParticipants': maxParticipants,
      'currentParticipants': currentParticipants,
      'entryFee': entryFee,
      'isRegistrationOpen': isRegistrationOpen,
      'imageUrl': imageUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  Event toEntity() {
    return Event(
      id: id,
      title: title,
      description: description,
      organizer: organizer,
      category: category,
      eventDate: eventDate,
      time: time,
      venue: venue,
      maxParticipants: maxParticipants,
      currentParticipants: currentParticipants,
      entryFee: entryFee,
      isRegistrationOpen: isRegistrationOpen,
      imageUrl: imageUrl,
      createdAt: createdAt,
    );
  }
}
