import 'package:collection/collection.dart';

/// A campus food outlet (canteen, food court, juice bar) from `vendors/{id}`.
class Vendor {
  final String id;
  final String name;
  final String location;
  final String campus;
  final String description;
  final String openHours;
  final bool isOpen;
  final List<String> tags;
  final double rating;
  final String? imageUrl;
  final DateTime? createdAt;

  const Vendor({
    required this.id,
    required this.name,
    required this.location,
    required this.campus,
    this.description = '',
    this.openHours = '',
    this.isOpen = true,
    this.tags = const [],
    this.rating = 0,
    this.imageUrl,
    this.createdAt,
  });

  /// "Block A, Central Campus" style label for cards.
  String get locationLabel => [location, campus].where((s) => s.trim().isNotEmpty).join(', ');

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Vendor &&
          other.id == id &&
          other.name == name &&
          other.location == location &&
          other.campus == campus &&
          other.description == description &&
          other.openHours == openHours &&
          other.isOpen == isOpen &&
          const DeepCollectionEquality().equals(other.tags, tags) &&
          other.rating == rating &&
          other.imageUrl == imageUrl &&
          other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, name, location, campus, isOpen, rating);

  @override
  String toString() => 'Vendor($id, $name)';
}
