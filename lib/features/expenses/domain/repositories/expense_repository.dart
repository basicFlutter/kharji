import '../../../../core/error/result.dart';
import '../entities/expense.dart';

/// Contract for persisting and querying expense transactions locally.
abstract class ExpenseRepository {
  /// Returns all stored expenses ordered from newest to oldest.
  Future<Result<List<Expense>>> getExpenses();

  /// Persists one or more [expenses] and returns them with assigned IDs.
  Future<Result<List<Expense>>> addExpenses(List<Expense> expenses);

  /// Deletes the expense with the given [id].
  Future<Result<void>> deleteExpense(int id);
}

