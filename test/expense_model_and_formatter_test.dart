import 'package:flutter_test/flutter_test.dart';
import 'package:kharji/core/error/failures.dart';
import 'package:kharji/core/error/result.dart';
import 'package:kharji/core/utils/persian_formatter.dart';
import 'package:kharji/features/expenses/data/models/expense_model.dart';
import 'package:kharji/features/expenses/domain/entities/expense_category.dart';

void main() {
  group('PersianFormatter', () {
    test('formats numbers and Toman with Persian digits and separators', () {
      expect(PersianFormatter.formatNumber(0), '۰');
      expect(PersianFormatter.formatNumber(1250000), '۱,۲۵۰,۰۰۰');
      expect(PersianFormatter.formatToman(250000), '۲۵۰,۰۰۰ تومان');
    });

    test('converts Persian and Arabic digits back to English ASCII', () {
      expect(PersianFormatter.toEnglishDigits('۲۵۰,۰۰۰'), '250,000');
      expect(PersianFormatter.toEnglishDigits('٤٠٠'), '400');
    });

    test('formats duration as MM:SS', () {
      expect(PersianFormatter.formatDuration(const Duration(seconds: 5)), '00:05');
      expect(
        PersianFormatter.formatDuration(const Duration(minutes: 1, seconds: 23)),
        '01:23',
      );
    });

    test('formats relative time for today, yesterday, and days ago', () {
      final now = DateTime(2026, 12, 13, 17, 0);
      final today = DateTime(2026, 12, 13, 13, 20);
      final yesterday = DateTime(2026, 12, 12, 19, 45);
      final twoDaysAgo = DateTime(2026, 12, 11, 10, 0);

      expect(
        PersianFormatter.formatRelativeTime(today, now: now),
        'امروز • ۱۳:۲۰',
      );
      expect(
        PersianFormatter.formatRelativeTime(yesterday, now: now),
        'دیروز • ۱۹:۴۵',
      );
      expect(
        PersianFormatter.formatRelativeTime(twoDaysAgo, now: now),
        '۲ روز پیش',
      );
    });

    test('converts Gregorian date to Jalali month and year', () {
      // 2026-12-13 corresponds to 22 Azar 1405
      final date = DateTime(2026, 12, 13);
      expect(PersianFormatter.persianMonthYear(date), 'آذر ۱۴۰۵');
    });
  });

  group('ExpenseCategory', () {
    test('resolves exact and ZWNJ-variant labels, falling back to other', () {
      expect(ExpenseCategory.fromLabel('خوراک'), ExpenseCategory.food);
      expect(ExpenseCategory.fromLabel('حمل‌ونقل'), ExpenseCategory.transport);
      expect(ExpenseCategory.fromLabel('حمل و نقل'), ExpenseCategory.transport);
      expect(ExpenseCategory.fromLabel('نامعتبر'), ExpenseCategory.other);
      expect(ExpenseCategory.fromLabel(null), ExpenseCategory.other);
    });
  });

  group('ExpenseModel', () {
    test('parses multi-expense AI JSON even inside markdown code fences', () {
      const raw = '''
```json
{
  "expenses": [
    {"title": "قهوه لاته", "amount": 250000, "category": "خوراک"},
    {"title": "بنزین سوپر", "amount": "۴۰۰,۰۰۰", "category": "حمل‌ونقل"}
  ]
}
```
''';
      final fixedTime = DateTime(2026, 12, 13, 12, 0);
      final list = ExpenseModel.parseAiResponseList(raw, createdAt: fixedTime);

      expect(list.length, 2);
      expect(list[0].title, 'قهوه لاته');
      expect(list[0].amount, 250000);
      expect(list[0].category, ExpenseCategory.food);
      expect(list[1].title, 'بنزین سوپر');
      expect(list[1].amount, 400000);
      expect(list[1].category, ExpenseCategory.transport);
    });

    test('throws FormatException when AI response has empty expenses list', () {
      expect(
        () => ExpenseModel.parseAiResponseList('{"expenses": []}'),
        throwsFormatException,
      );
    });

    test('round-trips SQLite map serialization', () {
      final created = DateTime(2026, 12, 13, 14, 30);
      final model = ExpenseModel(
        id: 7,
        title: 'خرید سوپرمارکت',
        amount: 720000,
        category: ExpenseCategory.shopping,
        createdAt: created,
      );

      final dbMap = model.toDbMap();
      final restored = ExpenseModel.fromDbMap(dbMap);

      expect(restored.id, 7);
      expect(restored.title, 'خرید سوپرمارکت');
      expect(restored.amount, 720000);
      expect(restored.category, ExpenseCategory.shopping);
      expect(restored.createdAt, created);
    });
  });

  group('Result', () {
    test('folds Success and Error branches cleanly', () {
      const Result<int> ok = Success(42);
      const Result<int> err = Error(NetworkFailure());

      expect(ok.fold((f) => -1, (v) => v), 42);
      expect(err.fold((f) => f.message, (v) => ''), contains('اینترنت'));
    });
  });
}

