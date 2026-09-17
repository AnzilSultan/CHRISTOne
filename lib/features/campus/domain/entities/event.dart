enum EventCategory {
  workshop('Workshop'),
  seminar('Seminar'),
  cultural('Cultural'),
  hackathon('Hackathon'),
  sports('Sports'),
  communityLunch('Community Lunch');

  const EventCategory(this.displayName);

  final String displayName;

  static EventCategory? tryParse(String? raw) {
    if (raw == null) return null;
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return null;
  }

  /// Categories a student can filter by on the Events tab. Community lunches
  /// have their own screen and banner.
  static List<EventCategory> get filterable => values
      .where((c) => c != EventCategory.communityLunch)
      .toList(growable: false);
}

/// A campus event at events/{id}. Public, read-only data; clients only ever
/// move `currentParticipants` by one when registering or cancelling.
class Event {
  final String id;
  final String title;
  final String description;
  final String organizer;
  final EventCategory category;
  final DateTime eventDate;
  final DateTime? endDate;
  final String timeLabel;
  final String venue;
  final String campus;
  final int? maxParticipants;
  final int currentParticipants;
  final double entryFee;
  final bool isRegistrationOpen;
  final DateTime? registrationDeadline;
  final bool isCommunityLunch;
  final String? imageUrl;
  final DateTime? createdAt;

  const Event({
    required this.id,
    required this.title,
    required this.description,
    required this.organizer,
    required this.category,
    required this.eventDate,
    this.endDate,
    required this.timeLabel,
    required this.venue,
    required this.campus,
    this.maxParticipants,
    required this.currentParticipants,
    required this.entryFee,
    required this.isRegistrationOpen,
    this.registrationDeadline,
    required this.isCommunityLunch,
    this.imageUrl,
    this.createdAt,
  });

  bool get isFree => entryFee <= 0;
  bool get hasCapacityLimit => maxParticipants != null && maxParticipants! > 0;
  bool get isFull =>
      hasCapacityLimit && currentParticipants >= maxParticipants!;

  /// Remaining seats, or null when the event has no capacity limit.
  int? get seatsLeft {
    final max = maxParticipants;
    if (max == null || max <= 0) return null;
    final left = max - currentParticipants;
    return left < 0 ? 0 : left;
  }

  /// True from the start of the event's day (so a lunch later today still
  /// counts as upcoming) until the day is over.
  bool isUpcoming([DateTime? now]) {
    final current = now ?? DateTime.now();
    final startOfToday = DateTime(current.year, current.month, current.day);
    return !eventDate.isBefore(startOfToday);
  }

  bool deadlinePassed([DateTime? now]) {
    final deadline = registrationDeadline;
    if (deadline == null) return false;
    return (now ?? DateTime.now()).isAfter(deadline);
  }

  bool canRegister([DateTime? now]) => registrationBlocker(now) == null;

  /// Why a student cannot register right now, or null when they can.
  String? registrationBlocker([DateTime? now]) {
    if (!isUpcoming(now)) return 'This event has already taken place.';
    if (!isRegistrationOpen) return 'Registration for this event is closed.';
    if (deadlinePassed(now)) return 'The registration deadline has passed.';
    if (isFull) return 'This event is full.';
    return null;
  }

  Event copyWith({
    int? currentParticipants,
    int? maxParticipants,
    bool? isRegistrationOpen,
    DateTime? registrationDeadline,
    DateTime? eventDate,
    double? entryFee,
  }) {
    return Event(
      id: id,
      title: title,
      description: description,
      organizer: organizer,
      category: category,
      eventDate: eventDate ?? this.eventDate,
      endDate: endDate,
      timeLabel: timeLabel,
      venue: venue,
      campus: campus,
      maxParticipants: maxParticipants ?? this.maxParticipants,
      currentParticipants: currentParticipants ?? this.currentParticipants,
      entryFee: entryFee ?? this.entryFee,
      isRegistrationOpen: isRegistrationOpen ?? this.isRegistrationOpen,
      registrationDeadline: registrationDeadline ?? this.registrationDeadline,
      isCommunityLunch: isCommunityLunch,
      imageUrl: imageUrl,
      createdAt: createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Event &&
          other.id == id &&
          other.title == title &&
          other.description == description &&
          other.organizer == organizer &&
          other.category == category &&
          other.eventDate == eventDate &&
          other.endDate == endDate &&
          other.timeLabel == timeLabel &&
          other.venue == venue &&
          other.campus == campus &&
          other.maxParticipants == maxParticipants &&
          other.currentParticipants == currentParticipants &&
          other.entryFee == entryFee &&
          other.isRegistrationOpen == isRegistrationOpen &&
          other.registrationDeadline == registrationDeadline &&
          other.isCommunityLunch == isCommunityLunch &&
          other.imageUrl == imageUrl &&
          other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    organizer,
    category,
    eventDate,
    endDate,
    timeLabel,
    venue,
    campus,
    maxParticipants,
    currentParticipants,
    entryFee,
    isRegistrationOpen,
    registrationDeadline,
    isCommunityLunch,
    imageUrl,
    createdAt,
  );

  @override
  String toString() => 'Event($id, $title, ${eventDate.toIso8601String()})';
}
