import 'package:flutter/foundation.dart';

import '../../../../core/utils/persian_formatter.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/repositories/expense_repository.dart';

/// State manager for stored expenses and dashboard aggregations.
class ExpenseProvider extends ChangeNotifier {
  final ExpenseRepository _expenseRepository;
  final DateTime Function() _nowProvider;

  ExpenseProvider({
    required ExpenseRepository expenseRepository,
    DateTime Function()? nowProvider,
  })  : _expenseRepository = expenseRepository,
        _nowProvider = nowProvider ?? DateTime.now;

  List<Expense> _expenses = const [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Expenses belonging to the current Jalali month.
  List<Expense> get currentMonthExpenses {
    final nowJalali = PersianFormatter.toJalali(_nowProvider());
    return _expenses.where((e) {
      final j = PersianFormatter.toJalali(e.createdAt);
      return j.year == nowJalali.year && j.month == nowJalali.month;
    }).toList();
  }

  /// Total spending in the current Jalali month.
  int get monthlyTotal =>
      currentMonthExpenses.fold<int>(0, (sum, e) => sum + e.amount);

  /// Total spending for today.
  int get todayTotal {
    final now = _nowProvider();
    return _expenses
        .where(
          (e) =>
              e.createdAt.year == now.year &&
              e.createdAt.month == now.month &&
              e.createdAt.day == now.day,
        )
        .fold<int>(0, (sum, e) => sum + e.amount);
  }

  /// Category totals for the current Jalali month.
  Map<ExpenseCategory, int> get categoryTotals {
    final totals = <ExpenseCategory, int>{};
    for (final expense in currentMonthExpenses) {
      totals.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    return totals;
  }

  /// Label of the highest-spending category this month, or `—` when empty.
  String get topCategoryLabel {
    final totals = categoryTotals;
    if (totals.isEmpty) return '—';
    final top = totals.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return top.key.label;
  }

  /// Loads all expenses from SQLite.
  Future<void> loadExpenses() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _expenseRepository.getExpenses();
    result.fold(
      (failure) {
        _errorMessage = failure.message;
      },
      (items) {
        _expenses = List<Expense>.unmodifiable(items);
      },
    );

    _isLoading = false;
    notifyListeners();
  }

  /// Persists [items] in SQLite and prepends them to the list.
  Future<bool> addExpenses(List<Expense> items) async {
    if (items.isEmpty) return false;
    _errorMessage = null;

    final result = await _expenseRepository.addExpenses(items);
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (saved) {
        final updated = [...saved.reversed, ..._expenses];
        updated.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        _expenses = List<Expense>.unmodifiable(updated);
        notifyListeners();
        return true;
      },
    );
  }

  /// Deletes the expense with [id] from SQLite and state.
  Future<bool> deleteExpense(int id) async {
    _errorMessage = null;
    final result = await _expenseRepository.deleteExpense(id);
    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (_) {
        _expenses = List<Expense>.unmodifiable(
          _expenses.where((e) => e.id != id),
        );
        notifyListeners();
        return true;
      },
    );
  }
}

