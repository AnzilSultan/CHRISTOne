/// A time-bound promotion from `offers/{id}`, tied to a meal, a combo or a
/// whole vendor.
class Offer {
  final String id;
  final String title;
  final String description;
  final String vendorId;
  final String vendorName;
  final String? mealId;
  final String? comboId;
  final double? discountPercent;
  final DateTime validFrom;
  final DateTime validUntil;
  final bool isActive;
  final DateTime? createdAt;

  const Offer({
    required this.id,
    required this.title,
    required this.description,
    required this.vendorId,
    required this.vendorName,
    this.mealId,
    this.comboId,
    this.discountPercent,
    required this.validFrom,
    required this.validUntil,
    this.isActive = true,
    this.createdAt,
  });

  bool get appliesToMeal => mealId != null && mealId!.isNotEmpty;
  bool get appliesToCombo => comboId != null && comboId!.isNotEmpty;
  bool get appliesToVendor => !appliesToMeal && !appliesToCombo;

  /// Active and inside its validity window at [now].
  bool isValidAt(DateTime now) =>
      isActive && !now.isBefore(validFrom) && !now.isAfter(validUntil);

  /// Whole days left until the offer ends (never negative).
  int daysLeft(DateTime now) {
    final diff = validUntil.difference(now).inDays;
    return diff < 0 ? 0 : diff;
  }

  bool get hasDiscountPercent => (discountPercent ?? 0) > 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Offer &&
          other.id == id &&
          other.title == title &&
          other.description == description &&
          other.vendorId == vendorId &&
          other.vendorName == vendorName &&
          other.mealId == mealId &&
          other.comboId == comboId &&
          other.discountPercent == discountPercent &&
          other.validFrom == validFrom &&
          other.validUntil == validUntil &&
          other.isActive == isActive &&
          other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, title, vendorId, mealId, comboId, validFrom, validUntil, isActive);

  @override
  String toString() => 'Offer($id, $title)';
}
