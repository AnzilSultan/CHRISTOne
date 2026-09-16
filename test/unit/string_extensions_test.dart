import 'package:flutter_test/flutter_test.dart';
import 'package:christone/core/extensions/string_extensions.dart';

void main() {
  group('StringExtensions.capitalize', () {
    test('capitalizes correctly', () {
      expect(''.capitalize, '');
      expect('hello'.capitalize, 'Hello');
      expect('WORLD'.capitalize, 'World');
    });
  });

  group('StringExtensions.initials', () {
    test('extracts initials properly', () {
      expect(''.initials, '');
      expect('John'.initials, 'J');
      expect('John Doe'.initials, 'JD');
      expect('Jane Alice Smith'.initials, 'JA');
      expect('  alex  turner  '.initials, 'AT');
    });
  });

  group('StringExtensions.obscureEmail', () {
    test('obscures email safely', () {
      expect('invalid'.obscureEmail, 'invalid');
      expect('john@example.com'.obscureEmail, 'j****n@example.com');
      expect('me@example.com'.obscureEmail, 'm***@example.com');
    });
  });

  group('StringExtensions email & password validation', () {
    test('isValidEmail and isValidPassword', () {
      expect('test@christuniversity.in'.isValidEmail, isTrue);
      expect('not-an-email'.isValidEmail, isFalse);
      expect('123456'.isValidPassword, isTrue);
      expect('123'.isValidPassword, isFalse);
    });
  });
}
