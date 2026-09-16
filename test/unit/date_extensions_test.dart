import 'package:flutter_test/flutter_test.dart';
import 'package:christone/core/extensions/date_extensions.dart';

void main() {
  group('DateExtensions', () {
    test('isToday identifies today correctly', () {
      final now = DateTime.now();
      expect(now.isToday, isTrue);
      expect(now.subtract(const Duration(days: 2)).isToday, isFalse);
    });

    test('isYesterday identifies yesterday correctly', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      expect(yesterday.isYesterday, isTrue);
      expect(DateTime.now().isYesterday, isFalse);
    });

    test('relativeDate returns Today and Yesterday', () {
      final now = DateTime.now();
      expect(now.relativeDate, 'Today');
      final yesterday = DateTime(now.year, now.month, now.day - 1, 12, 0);
      expect(yesterday.relativeDate, 'Yesterday');
    });

    test('startOfDay and endOfDay', () {
      final date = DateTime(2026, 9, 5, 14, 30, 45);
      expect(date.startOfDay, DateTime(2026, 9, 5, 0, 0, 0));
      expect(date.endOfDay, DateTime(2026, 9, 5, 23, 59, 59, 999));
    });

    test('startOfMonth and endOfMonth', () {
      final date = DateTime(2026, 2, 15);
      expect(date.startOfMonth, DateTime(2026, 2, 1));
      final endOfFeb = date.endOfMonth;
      expect(endOfFeb.month, 2);
      expect(endOfFeb.day, 28);
    });
  });
}
