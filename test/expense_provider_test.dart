import 'package:flutter_test/flutter_test.dart';
import 'package:kharji/core/error/failures.dart';
import 'package:kharji/core/error/result.dart';
import 'package:kharji/features/expenses/domain/entities/expense.dart';
import 'package:kharji/features/expenses/domain/entities/expense_category.dart';
import 'package:kharji/features/expenses/domain/repositories/expense_repository.dart';
import 'package:kharji/features/expenses/presentation/providers/expense_provider.dart';

class _FakeExpenseRepository implements ExpenseRepository {
  final List<Expense> stored = [];
  int _nextId = 1;
  bool shouldFail = false;

  @override
  Future<Result<List<Expense>>> getExpenses() async {
    if (shouldFail) return const Error(DatabaseFailure('خطا در خواندن'));
    return Success(List<Expense>.from(stored));
  }

  @override
  Future<Result<List<Expense>>> addExpenses(List<Expense> expenses) async {
    if (shouldFail) return const Error(DatabaseFailure('خطا در ذخیره'));
    final saved = expenses
        .map((e) => e.copyWith(id: _nextId++))
        .toList();
    stored.insertAll(0, saved.reversed);
    return Success(saved);
  }

  @override
  Future<Result<void>> deleteExpense(int id) async {
    if (shouldFail) return const Error(DatabaseFailure('خطا در حذف'));
    stored.removeWhere((e) => e.id == id);
    return const Success(null);
  }
}

void main() {
  group('ExpenseProvider', () {
    late _FakeExpenseRepository repo;
    late ExpenseProvider provider;
    final fixedNow = DateTime(2026, 12, 13, 14, 0);

    setUp(() {
      repo = _FakeExpenseRepository();
      provider = ExpenseProvider(
        expenseRepository: repo,
        nowProvider: () => fixedNow,
      );
    });

    test('loads expenses and computes monthly, today, and top category', () async {
      repo.stored.addAll([
        Expense(
          id: 1,
          title: 'ناهار',
          amount: 400000,
          category: ExpenseCategory.food,
          createdAt: DateTime(2026, 12, 13, 12, 0),
        ),
        Expense(
          id: 2,
          title: 'بنزین',
          amount: 150000,
          category: ExpenseCategory.transport,
          createdAt: DateTime(2026, 12, 12, 10, 0),
        ),
      ]);

      await provider.loadExpenses();

      expect(provider.expenses.length, 2);
      expect(provider.monthlyTotal, 550000);
      expect(provider.todayTotal, 400000);
      expect(provider.topCategoryLabel, 'خوراک');
      expect(provider.categoryTotals[ExpenseCategory.food], 400000);
    });

    test('adds and deletes expenses while updating aggregations', () async {
      final okAdd = await provider.addExpenses([
        Expense(
          title: 'قهوه',
          amount: 250000,
          category: ExpenseCategory.food,
          createdAt: fixedNow,
        ),
        Expense(
          title: 'اسنپ',
          amount: 300000,
          category: ExpenseCategory.transport,
          createdAt: fixedNow,
        ),
      ]);

      expect(okAdd, isTrue);
      expect(provider.expenses.length, 2);
      expect(provider.monthlyTotal, 550000);
      expect(provider.topCategoryLabel, 'حمل‌ونقل');

      final transportId = provider.expenses
          .firstWhere((e) => e.title == 'اسنپ')
          .id!;
      final okDel = await provider.deleteExpense(transportId);

      expect(okDel, isTrue);
      expect(provider.expenses.length, 1);
      expect(provider.monthlyTotal, 250000);
      expect(provider.topCategoryLabel, 'خوراک');
    });

    test('sets errorMessage when repository fails', () async {
      repo.shouldFail = true;
      await provider.loadExpenses();

      expect(provider.errorMessage, 'خطا در خواندن');
      expect(provider.expenses, isEmpty);
    });
  });
}

