class Event {
  final String id;
  final String title;
  final String description;
  final String organizer;
  final String category;
  final DateTime eventDate;
  final String? time;
  final String venue;
  final int? maxParticipants;
  final int currentParticipants;
  final double? entryFee;
  final bool isRegistrationOpen;
  final String? imageUrl;
  final DateTime createdAt;

  const Event({
    required this.id,
    required this.title,
    required this.description,
    required this.organizer,
    required this.category,
    required this.eventDate,
    this.time,
    required this.venue,
    this.maxParticipants,
    required this.currentParticipants,
    this.entryFee,
    required this.isRegistrationOpen,
    this.imageUrl,
    required this.createdAt,
  });

  Event copyWith({
    String? id,
    String? title,
    String? description,
    String? organizer,
    String? category,
    DateTime? eventDate,
    String? time,
    String? venue,
    int? maxParticipants,
    int? currentParticipants,
    double? entryFee,
    bool? isRegistrationOpen,
    String? imageUrl,
    DateTime? createdAt,
  }) {
    return Event(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      organizer: organizer ?? this.organizer,
      category: category ?? this.category,
      eventDate: eventDate ?? this.eventDate,
      time: time ?? this.time,
      venue: venue ?? this.venue,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      currentParticipants: currentParticipants ?? this.currentParticipants,
      entryFee: entryFee ?? this.entryFee,
      isRegistrationOpen: isRegistrationOpen ?? this.isRegistrationOpen,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Event &&
        other.id == id &&
        other.title == title &&
        other.description == description &&
        other.organizer == organizer &&
        other.category == category &&
        other.eventDate == eventDate &&
        other.time == time &&
        other.venue == venue &&
        other.maxParticipants == maxParticipants &&
        other.currentParticipants == currentParticipants &&
        other.entryFee == entryFee &&
        other.isRegistrationOpen == isRegistrationOpen &&
        other.imageUrl == imageUrl &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        description.hashCode ^
        organizer.hashCode ^
        category.hashCode ^
        eventDate.hashCode ^
        time.hashCode ^
        venue.hashCode ^
        maxParticipants.hashCode ^
        currentParticipants.hashCode ^
        entryFee.hashCode ^
        isRegistrationOpen.hashCode ^
        imageUrl.hashCode ^
        createdAt.hashCode;
  }
}
