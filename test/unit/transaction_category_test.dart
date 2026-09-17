import 'package:christone/features/dashboard/data/models/transaction_model.dart';
import 'package:christone/features/dashboard/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TransactionCategory', () {
    test('splits into expense and income sets that cover every value', () {
      final expense = TransactionCategory.expenseCategories;
      final income = TransactionCategory.incomeCategories;
      expect(expense.every((c) => c.isExpense), isTrue);
      expect(income.every((c) => c.isIncome), isTrue);
      expect(expense.length + income.length, TransactionCategory.values.length);
      expect(TransactionCategory.forType(TransactionType.income), income);
      expect(TransactionCategory.forType(TransactionType.expense), expense);
    });

    test('parses current names exactly', () {
      expect(TransactionCategory.parse('food', TransactionType.expense), TransactionCategory.food);
      expect(TransactionCategory.parse('inHouseProject', TransactionType.income),
          TransactionCategory.inHouseProject);
    });

    test('maps legacy names written by earlier app versions', () {
      expect(TransactionCategory.parse('education', TransactionType.expense), TransactionCategory.academics);
      expect(TransactionCategory.parse('utilities', TransactionType.expense), TransactionCategory.bills);
      expect(TransactionCategory.parse('income', TransactionType.income), TransactionCategory.otherIncome);
      expect(TransactionCategory.parse('other', TransactionType.expense), TransactionCategory.others);
      expect(TransactionCategory.parse('other', TransactionType.income), TransactionCategory.otherIncome);
    });

    test('falls back by type for unknown or missing values', () {
      expect(TransactionCategory.parse(null, TransactionType.expense), TransactionCategory.others);
      expect(TransactionCategory.parse('garbage', TransactionType.income), TransactionCategory.otherIncome);
    });

    test('paletteIndex is stable within a type', () {
      expect(TransactionCategory.food.paletteIndex, 0);
      expect(TransactionCategory.allowance.paletteIndex, 0);
      expect(TransactionCategory.others.paletteIndex, TransactionCategory.expenseCategories.length - 1);
    });
  });

  group('Transaction', () {
    test('signedAmount is negative for expenses and positive for income', () {
      final base = Transaction(
        id: 't',
        userId: 'u',
        type: TransactionType.expense,
        amount: 500,
        category: TransactionCategory.food,
        title: 'Lunch',
        date: DateTime(2026, 9, 17),
      );
      expect(base.signedAmount, -500);
      expect(base.copyWith(type: TransactionType.income).signedAmount, 500);
      expect(base.currency, 'INR');
      expect(base.source, TransactionSource.manual);
    });

    test('deterministic ids combine source and reference', () {
      expect(TransactionModel.deterministicId(TransactionSource.projectIncome, 'project_x'),
          'projectIncome_project_x');
      expect(TransactionModel.deterministicId(TransactionSource.eventFee, 'event_y'), 'eventFee_event_y');
    });
  });
}
