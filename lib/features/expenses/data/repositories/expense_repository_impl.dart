import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expense_repository.dart';
import '../datasources/local/expense_local_datasource.dart';
import '../models/expense_model.dart';

/// SQLite-backed implementation of [ExpenseRepository].
class ExpenseRepositoryImpl implements ExpenseRepository {
  final ExpenseLocalDatasource _localDatasource;

  ExpenseRepositoryImpl({required ExpenseLocalDatasource localDatasource})
      : _localDatasource = localDatasource;

  @override
  Future<Result<List<Expense>>> getExpenses() async {
    try {
      final models = await _localDatasource.getExpenses();
      return Success(models.map((m) => m.toEntity()).toList());
    } catch (_) {
      return const Error(DatabaseFailure('خطا در خواندن لیست هزینه‌ها.'));
    }
  }

  @override
  Future<Result<List<Expense>>> addExpenses(List<Expense> expenses) async {
    try {
      final models = expenses.map(ExpenseModel.fromEntity).toList();
      final saved = await _localDatasource.insertExpenses(models);
      return Success(saved.map((m) => m.toEntity()).toList());
    } catch (_) {
      return const Error(DatabaseFailure('خطا در ذخیره هزینه‌ها در دیتابیس.'));
    }
  }

  @override
  Future<Result<void>> deleteExpense(int id) async {
    try {
      await _localDatasource.deleteExpense(id);
      return const Success(null);
    } catch (_) {
      return const Error(DatabaseFailure('خطا در حذف تراکنش.'));
    }
  }
}

