import 'expense_category.dart';

/// Pure domain entity representing a single expense transaction in Toman.
class Expense {
  final int? id;
  final String title;
  final int amount;
  final ExpenseCategory category;
  final DateTime createdAt;

  const Expense({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.createdAt,
  });

  /// Returns a copy of this expense with the specified fields replaced.
  Expense copyWith({
    int? id,
    String? title,
    int? amount,
    ExpenseCategory? category,
    DateTime? createdAt,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Expense &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          amount == other.amount &&
          category == other.category &&
          createdAt == other.createdAt;

  @override
  int get hashCode => Object.hash(id, title, amount, category, createdAt);
}

