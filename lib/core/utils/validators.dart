import 'package:christone/core/constants/app_constants.dart';

abstract final class Validators {
  static final RegExp _emailRegex =
      RegExp(r'^[\w.+-]+@([\w-]+\.)+[A-Za-z]{2,}$');

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    if (!_emailRegex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name is required';
    if (value.trim().length < 2) return 'Name is too short';
    return null;
  }

  static String? amount(String? value) {
    if (value == null || value.trim().isEmpty) return 'Amount is required';
    final parsed = double.tryParse(value.trim());
    if (parsed == null) return 'Enter a valid amount';
    if (parsed <= 0) return 'Amount must be greater than zero';
    if (parsed > 10000000) return 'Amount is too large';
    return null;
  }

  static String? Function(String?) required(String message) {
    return (String? value) {
      if (value == null || value.trim().isEmpty) return message;
      return null;
    };
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone number is required';
    final digits = value.replaceAll(RegExp(r'[\s-]'), '');
    final RegExp regex = RegExp(r'^\+?[0-9]{10,14}$');
    if (!regex.hasMatch(digits)) return 'Enter a valid phone number';
    return null;
  }

  static String? optionalPhone(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return phone(value);
  }

  static String? registerNumber(String? value) {
    if (value == null || value.trim().isEmpty) return 'Register number is required';
    if (!RegExp(r'^[A-Za-z0-9]{4,15}$').hasMatch(value.trim())) {
      return 'Enter a valid register number';
    }
    return null;
  }

  static String? budget(
    String? value, {
    int min = AppConstants.minMonthlyBudget,
    int max = AppConstants.maxMonthlyBudget,
  }) {
    if (value == null || value.trim().isEmpty) return 'Budget is required';
    final parsed = double.tryParse(value.trim().replaceAll(',', ''));
    if (parsed == null) return 'Enter a valid budget amount';
    if (parsed < min) return 'Minimum budget is ₹$min';
    if (parsed > max) return 'Maximum budget is ₹$max';
    return null;
  }

  static String? mealBudget(String? value) => budget(
        value,
        min: AppConstants.minWeeklyMealBudget,
        max: AppConstants.maxWeeklyMealBudget,
      );

  static String? Function(T?) requiredChoice<T>(String message) {
    return (T? value) => value == null ? message : null;
  }
}
