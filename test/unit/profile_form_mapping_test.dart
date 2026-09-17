import 'package:christone/features/auth/domain/entities/app_user.dart';
import 'package:christone/features/profile/domain/services/profile_form_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const user = AppUser(
    uid: 'u1',
    email: 'student@christuniversity.in',
    displayName: 'Anita Rao',
    preferredName: 'Anu',
    phoneNumber: '9876543210',
    department: 'Computer Science',
    yearOfStudy: 2,
    registerNumber: '2262045',
    campus: 'Central Campus',
    residentType: 'Hosteller',
    monthlyBudget: 10000,
    weeklyMealBudget: 900,
    mealPreference: 'Veg',
  );

  group('ProfileFormValues.fromUser', () {
    test('mirrors the stored profile as form text', () {
      final values = ProfileFormValues.fromUser(user);
      expect(values.fullName, 'Anita Rao');
      expect(values.preferredName, 'Anu');
      expect(values.phone, '9876543210');
      expect(values.registerNumber, '2262045');
      expect(values.department, 'Computer Science');
      expect(values.yearOfStudy, 2);
      expect(values.campus, 'Central Campus');
      expect(values.residentType, 'Hosteller');
      expect(values.mealPreference, 'Veg');
      expect(values.monthlyBudget, '10000');
      expect(values.weeklyMealBudget, '900');
    });

    test('renders unset optional fields as empty text', () {
      const bare = AppUser(uid: 'u2', email: 'x@y.in', displayName: 'X');
      final values = ProfileFormValues.fromUser(bare);
      expect(values.preferredName, '');
      expect(values.phone, '');
      expect(values.registerNumber, '');
      expect(values.department, isNull);
      expect(values.yearOfStudy, isNull);
      expect(values.monthlyBudget, '');
      expect(values.weeklyMealBudget, '');
    });
  });

  group('ProfileFormMapper.changedFields', () {
    test('returns an empty map when nothing changed', () {
      final form = ProfileFormValues.fromUser(user);
      expect(ProfileFormMapper.changedFields(user, form), isEmpty);
    });

    test('ignores whitespace-only differences', () {
      const form = ProfileFormValues(
        fullName: '  Anita Rao  ',
        preferredName: ' Anu ',
        phone: '9876543210 ',
        registerNumber: ' 2262045',
        department: 'Computer Science',
        yearOfStudy: 2,
        campus: 'Central Campus',
        residentType: 'Hosteller',
        mealPreference: 'Veg',
        monthlyBudget: ' 10,000 ',
        weeklyMealBudget: '900',
      );
      expect(ProfileFormMapper.changedFields(user, form), isEmpty);
    });

    test('includes only the fields that changed, trimmed', () {
      const form = ProfileFormValues(
        fullName: '  Anita R. Rao ',
        preferredName: 'Anu',
        phone: '9876543210',
        registerNumber: '2262045',
        department: 'Data Science',
        yearOfStudy: 2,
        campus: 'Central Campus',
        residentType: 'Hosteller',
        mealPreference: 'Veg',
        monthlyBudget: '10000',
        weeklyMealBudget: '900',
      );
      expect(ProfileFormMapper.changedFields(user, form), {
        'displayName': 'Anita R. Rao',
        'department': 'Data Science',
      });
    });

    test('parses budgets to doubles and stores year of study as int', () {
      const form = ProfileFormValues(
        fullName: 'Anita Rao',
        preferredName: 'Anu',
        phone: '9876543210',
        registerNumber: '2262045',
        department: 'Computer Science',
        yearOfStudy: 3,
        campus: 'Central Campus',
        residentType: 'Hosteller',
        mealPreference: 'Veg',
        monthlyBudget: '12,500',
        weeklyMealBudget: '1100',
      );
      final fields = ProfileFormMapper.changedFields(user, form);
      expect(fields['yearOfStudy'], 3);
      expect(fields['yearOfStudy'], isA<int>());
      expect(fields['monthlyBudget'], 12500.0);
      expect(fields['monthlyBudget'], isA<double>());
      expect(fields['weeklyMealBudget'], 1100.0);
      expect(fields.length, 3);
    });

    test('never writes an empty display name or an empty budget', () {
      final form = ProfileFormValues.fromUser(user);
      final blank = ProfileFormValues(
        fullName: '   ',
        preferredName: form.preferredName,
        phone: form.phone,
        registerNumber: form.registerNumber,
        department: form.department,
        yearOfStudy: form.yearOfStudy,
        campus: form.campus,
        residentType: form.residentType,
        mealPreference: form.mealPreference,
        monthlyBudget: '',
        weeklyMealBudget: 'abc',
      );
      expect(ProfileFormMapper.changedFields(user, blank), isEmpty);
    });

    test('clears an optional text field that was emptied', () {
      final form = ProfileFormValues.fromUser(user);
      final cleared = ProfileFormValues(
        fullName: form.fullName,
        preferredName: '   ',
        phone: form.phone,
        registerNumber: form.registerNumber,
        department: form.department,
        yearOfStudy: form.yearOfStudy,
        campus: form.campus,
        residentType: form.residentType,
        mealPreference: form.mealPreference,
        monthlyBudget: form.monthlyBudget,
        weeklyMealBudget: form.weeklyMealBudget,
      );
      final fields = ProfileFormMapper.changedFields(user, cleared);
      expect(fields.containsKey('preferredName'), isTrue);
      expect(fields['preferredName'], isNull);
      expect(fields.length, 1);
    });

    test('keeps a stored choice when the dropdown is left unselected', () {
      final offList = user.copyWith(department: 'Astrophysics');
      const form = ProfileFormValues(
        fullName: 'Anita Rao',
        preferredName: 'Anu',
        phone: '9876543210',
        registerNumber: '2262045',
        yearOfStudy: 2,
        campus: 'Central Campus',
        residentType: 'Hosteller',
        mealPreference: 'Veg',
        monthlyBudget: '10000',
        weeklyMealBudget: '900',
      );
      expect(ProfileFormMapper.changedFields(offList, form), isEmpty);
    });

    test('fills optional fields on a bare profile', () {
      const bare = AppUser(uid: 'u2', email: 'x@y.in', displayName: 'X');
      const form = ProfileFormValues(
        fullName: 'X',
        phone: '9876543210',
        registerNumber: '2262045',
        department: 'Law',
        yearOfStudy: 1,
        campus: 'Kengeri Campus',
        residentType: 'Day Scholar',
        mealPreference: 'Jain',
        monthlyBudget: '8000',
        weeklyMealBudget: '700',
      );
      expect(ProfileFormMapper.changedFields(bare, form), {
        'phoneNumber': '9876543210',
        'registerNumber': '2262045',
        'department': 'Law',
        'yearOfStudy': 1,
        'campus': 'Kengeri Campus',
        'residentType': 'Day Scholar',
        'mealPreference': 'Jain',
        'monthlyBudget': 8000.0,
        'weeklyMealBudget': 700.0,
      });
    });
  });

  group('ProfileFormMapper.parseAmount', () {
    test('accepts digits with commas and spaces', () {
      expect(ProfileFormMapper.parseAmount(' 1,23,456 '), 123456.0);
      expect(ProfileFormMapper.parseAmount('900'), 900.0);
      expect(ProfileFormMapper.parseAmount('1250.50'), 1250.5);
    });

    test('rejects empty, non-numeric and non-positive input', () {
      expect(ProfileFormMapper.parseAmount(''), isNull);
      expect(ProfileFormMapper.parseAmount('   '), isNull);
      expect(ProfileFormMapper.parseAmount('abc'), isNull);
      expect(ProfileFormMapper.parseAmount('0'), isNull);
      expect(ProfileFormMapper.parseAmount('-500'), isNull);
    });
  });

  group('ProfileFormMapper.amountText', () {
    test('renders whole rupees without a decimal part', () {
      expect(ProfileFormMapper.amountText(10000), '10000');
      expect(ProfileFormMapper.amountText(900.0), '900');
    });

    test('keeps a fractional value and blanks unset values', () {
      expect(ProfileFormMapper.amountText(1250.5), '1250.5');
      expect(ProfileFormMapper.amountText(null), '');
      expect(ProfileFormMapper.amountText(0), '');
    });
  });

  group('ProfileFormMapper.suggestedWeeklyMealBudget', () {
    test('takes 40% of the monthly budget per 4.345 weeks, rounded to 50', () {
      // 10000 * 0.4 / 4.345 = 920.6 -> 900
      expect(ProfileFormMapper.suggestedWeeklyMealBudget(10000), 900.0);
      // 15000 * 0.4 / 4.345 = 1380.9 -> 1400
      expect(ProfileFormMapper.suggestedWeeklyMealBudget(15000), 1400.0);
      // 5000 * 0.4 / 4.345 = 460.3 -> 450
      expect(ProfileFormMapper.suggestedWeeklyMealBudget(5000), 450.0);
    });

    test('is null without a usable monthly budget', () {
      expect(ProfileFormMapper.suggestedWeeklyMealBudget(null), isNull);
      expect(ProfileFormMapper.suggestedWeeklyMealBudget(0), isNull);
      expect(ProfileFormMapper.suggestedWeeklyMealBudget(-100), isNull);
    });
  });
}
