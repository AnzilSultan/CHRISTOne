/// Shared option lists used by onboarding, profile editing and settings so the
/// same vocabulary is used everywhere and stored values always round-trip.
abstract final class AppOptions {
  static const List<String> departments = [
    'Computer Science',
    'Data Science',
    'Engineering',
    'Commerce',
    'Management',
    'Economics',
    'Psychology',
    'Arts',
    'Science',
    'Law',
    'Media Studies',
    'Other',
  ];

  static const List<int> yearsOfStudy = [1, 2, 3, 4, 5];

  static const List<String> campuses = [
    'Central Campus',
    'Bannerghatta Road Campus',
    'Kengeri Campus',
    'Yeshwanthpur Campus',
    'Pune Lavasa Campus',
    'Delhi NCR Campus',
  ];

  /// Stored values for the dietary preference. Matches the meal catalogue
  /// filters (`isVeg` on meals).
  static const List<String> mealPreferences = ['Veg', 'Non-Veg', 'Jain'];

  static const List<String> residentTypes = ['Hosteller', 'Day Scholar'];

  static const List<String> themeModes = ['system', 'light', 'dark'];

  static bool isVegetarianPreference(String? pref) =>
      pref == 'Veg' || pref == 'Jain';
}
