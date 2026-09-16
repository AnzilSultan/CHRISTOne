import 'package:christone/core/constants/app_constants.dart';
import 'package:christone/features/auth/domain/entities/app_user.dart';

/// Raw values captured by the Edit Profile form. Text fields are kept as the
/// user typed them; [ProfileFormMapper] trims and parses.
class ProfileFormValues {
  final String fullName;
  final String preferredName;
  final String phone;
  final String registerNumber;
  final String? department;
  final int? yearOfStudy;
  final String? campus;
  final String? residentType;
  final String? mealPreference;
  final String monthlyBudget;
  final String weeklyMealBudget;

  const ProfileFormValues({
    this.fullName = '',
    this.preferredName = '',
    this.phone = '',
    this.registerNumber = '',
    this.department,
    this.yearOfStudy,
    this.campus,
    this.residentType,
    this.mealPreference,
    this.monthlyBudget = '',
    this.weeklyMealBudget = '',
  });

  /// Form values that mirror the stored profile, used to prefill the form.
  factory ProfileFormValues.fromUser(AppUser user) {
    return ProfileFormValues(
      fullName: user.displayName,
      preferredName: user.preferredName ?? '',
      phone: user.phoneNumber ?? '',
      registerNumber: user.registerNumber ?? '',
      department: user.department,
      yearOfStudy: user.yearOfStudy,
      campus: user.campus,
      residentType: user.residentType,
      mealPreference: user.mealPreference,
      monthlyBudget: ProfileFormMapper.amountText(user.monthlyBudget),
      weeklyMealBudget: ProfileFormMapper.amountText(user.weeklyMealBudget),
    );
  }
}

/// Pure helpers that turn form values into the minimal `users/{uid}` update.
abstract final class ProfileFormMapper {
  /// Builds the map of fields that actually changed compared with [current].
  ///
  /// Strings are trimmed; an unchanged value (including an untouched empty
  /// field) is left out so the write never clobbers data the form did not
  /// touch. A dropdown left unselected (only possible when the stored value is
  /// not in the option list) keeps the stored value. Budgets are parsed to
  /// doubles; an empty budget field is ignored.
  static Map<String, dynamic> changedFields(AppUser current, ProfileFormValues form) {
    final fields = <String, dynamic>{};

    final fullName = form.fullName.trim();
    if (fullName.isNotEmpty && fullName != current.displayName.trim()) {
      fields['displayName'] = fullName;
    }

    _putOptionalText(fields, 'preferredName', form.preferredName, current.preferredName);
    _putOptionalText(fields, 'phoneNumber', form.phone, current.phoneNumber);
    _putOptionalText(fields, 'registerNumber', form.registerNumber, current.registerNumber);

    _putChoice(fields, 'department', form.department, current.department);
    _putChoice(fields, 'yearOfStudy', form.yearOfStudy, current.yearOfStudy);
    _putChoice(fields, 'campus', form.campus, current.campus);
    _putChoice(fields, 'residentType', form.residentType, current.residentType);
    _putChoice(fields, 'mealPreference', form.mealPreference, current.mealPreference);

    _putAmount(fields, 'monthlyBudget', form.monthlyBudget, current.monthlyBudget);
    _putAmount(fields, 'weeklyMealBudget', form.weeklyMealBudget, current.weeklyMealBudget);

    return fields;
  }

  /// Parses a rupee amount typed by the user. Commas and surrounding spaces
  /// are ignored; empty, non-numeric or non-positive input yields null.
  static double? parseAmount(String raw) {
    final cleaned = raw.trim().replaceAll(',', '');
    if (cleaned.isEmpty) return null;
    final value = double.tryParse(cleaned);
    if (value == null || value <= 0 || !value.isFinite) return null;
    return value;
  }

  /// Text shown in a numeric budget field for a stored value. Whole rupees
  /// are rendered without a decimal part so the digits-only formatter accepts
  /// them; null or non-positive values render as an empty field.
  static String amountText(double? value) {
    if (value == null || value <= 0) return '';
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return value.toString();
  }

  /// Suggested weekly meal budget: [AppConstants.suggestedFoodShare] of the
  /// monthly budget spread over [AppConstants.weeksPerMonth] weeks, rounded to
  /// the nearest 50 rupees. Null when there is no usable monthly budget.
  static double? suggestedWeeklyMealBudget(double? monthlyBudget) {
    if (monthlyBudget == null || monthlyBudget <= 0) return null;
    final weekly = monthlyBudget * AppConstants.suggestedFoodShare / AppConstants.weeksPerMonth;
    return (weekly / 50).round() * 50.0;
  }

  static void _putOptionalText(
    Map<String, dynamic> fields,
    String key,
    String raw,
    String? current,
  ) {
    final value = raw.trim();
    final existing = current?.trim() ?? '';
    if (value == existing) return;
    fields[key] = value.isEmpty ? null : value;
  }

  static void _putChoice<T>(Map<String, dynamic> fields, String key, T? value, T? current) {
    if (value == null || value == current) return;
    fields[key] = value;
  }

  static void _putAmount(Map<String, dynamic> fields, String key, String raw, double? current) {
    final value = parseAmount(raw);
    if (value == null || value == current) return;
    fields[key] = value;
  }
}
