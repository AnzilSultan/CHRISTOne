import 'package:christone/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('returns error for null or empty email', () {
      expect(Validators.email(null), 'Email is required');
      expect(Validators.email(''), 'Email is required');
      expect(Validators.email('   '), 'Email is required');
    });

    test('returns error for invalid email formats', () {
      expect(Validators.email('invalid-email'), 'Enter a valid email address');
      expect(Validators.email('test@'), 'Enter a valid email address');
      expect(Validators.email('@domain.com'), 'Enter a valid email address');
      expect(Validators.email('user@.com'), 'Enter a valid email address');
    });

    test('returns null for valid emails', () {
      expect(Validators.email('student@christuniversity.in'), isNull);
      expect(Validators.email('user.name@domain.co'), isNull);
      expect(Validators.email('   test@example.com   '), isNull);
    });
  });

  group('Validators.password', () {
    test('returns error for null or empty password', () {
      expect(Validators.password(null), 'Password is required');
      expect(Validators.password(''), 'Password is required');
    });

    test('returns error for short password', () {
      expect(Validators.password('12345'), 'Password must be at least 6 characters');
    });

    test('returns null for valid password', () {
      expect(Validators.password('123456'), isNull);
      expect(Validators.password('securePassword123!'), isNull);
    });
  });

  group('Validators.amount', () {
    test('returns error for empty or null', () {
      expect(Validators.amount(null), 'Amount is required');
      expect(Validators.amount(''), 'Amount is required');
      expect(Validators.amount('  '), 'Amount is required');
    });

    test('returns error for non-numeric or negative/zero amounts', () {
      expect(Validators.amount('abc'), 'Enter a valid amount');
      expect(Validators.amount('0'), 'Amount must be greater than zero');
      expect(Validators.amount('-50'), 'Amount must be greater than zero');
    });

    test('returns null for valid amounts', () {
      expect(Validators.amount('100'), isNull);
      expect(Validators.amount('150.50'), isNull);
    });
  });

  group('Validators.budget', () {
    test('validates minimum and maximum limits', () {
      expect(Validators.budget(null), 'Budget is required');
      expect(Validators.budget('500', min: 1000), 'Minimum budget is ₹1000');
      expect(Validators.budget('60000', max: 50000), 'Maximum budget is ₹50000');
      expect(Validators.budget('5000', min: 1000, max: 50000), isNull);
    });
  });

  group('Validators.phone', () {
    test('validates phone numbers', () {
      expect(Validators.phone(null), 'Phone number is required');
      expect(Validators.phone('123'), 'Enter a valid phone number');
      expect(Validators.phone('+919876543210'), isNull);
      expect(Validators.phone('9876543210'), isNull);
    });
  });
}
