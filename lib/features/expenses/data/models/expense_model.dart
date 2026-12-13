import 'dart:convert';

import '../../../../core/utils/persian_formatter.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';

/// Data model bridging [Expense] with SQLite rows and AI JSON payloads.
class ExpenseModel {
  final int? id;
  final String title;
  final int amount;
  final ExpenseCategory category;
  final DateTime createdAt;

  const ExpenseModel({
    this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.createdAt,
  });

  /// Creates a model from a domain [Expense].
  factory ExpenseModel.fromEntity(Expense expense) {
    return ExpenseModel(
      id: expense.id,
      title: expense.title,
      amount: expense.amount,
      category: expense.category,
      createdAt: expense.createdAt,
    );
  }

  /// Converts this model into a pure domain [Expense].
  Expense toEntity() {
    return Expense(
      id: id,
      title: title,
      amount: amount,
      category: category,
      createdAt: createdAt,
    );
  }

  /// Parses a single SQLite row map into an [ExpenseModel].
  factory ExpenseModel.fromDbMap(Map<String, dynamic> map) {
    return ExpenseModel(
      id: map['id'] as int?,
      title: (map['title'] as String).trim(),
      amount: (map['amount'] as num).toInt(),
      category: ExpenseCategory.fromLabel(map['category'] as String?),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// Serializes this model into a SQLite row map.
  Map<String, dynamic> toDbMap() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'amount': amount,
      'category': category.label,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Parses a single AI JSON expense object.
  ///
  /// Throws [FormatException] if `title` is empty or `amount` is not positive.
  factory ExpenseModel.fromAiJson(
    Map<String, dynamic> json, {
    DateTime? createdAt,
  }) {
    final rawTitle = json['title']?.toString().trim() ?? '';
    if (rawTitle.isEmpty) {
      throw const FormatException('Expense title cannot be empty.');
    }

    final parsedAmount = _parseAmount(json['amount']);
    if (parsedAmount == null || parsedAmount <= 0) {
      throw const FormatException('Expense amount must be a positive integer.');
    }

    return ExpenseModel(
      title: rawTitle,
      amount: parsedAmount,
      category: ExpenseCategory.fromLabel(json['category']?.toString()),
      createdAt: createdAt ?? DateTime.now(),
    );
  }

  /// Parses a raw AI response string containing `{"expenses": [...]}`.
  ///
  /// Strips optional Markdown code fences before decoding. Throws
  /// [FormatException] if JSON is invalid or no valid expenses are found.
  static List<ExpenseModel> parseAiResponseList(
    String rawResponse, {
    DateTime? createdAt,
  }) {
    final cleaned = _stripCodeFences(rawResponse);
    final decoded = jsonDecode(cleaned);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('AI response root must be a JSON object.');
    }

    final items = decoded['expenses'];
    if (items is! List || items.isEmpty) {
      throw const FormatException('AI response contains no expenses.');
    }

    final timestamp = createdAt ?? DateTime.now();
    final results = <ExpenseModel>[];
    for (final item in items) {
      if (item is Map<String, dynamic>) {
        try {
          results.add(ExpenseModel.fromAiJson(item, createdAt: timestamp));
        } on FormatException {
          // Skip malformed individual item while keeping valid siblings.
        }
      }
    }

    if (results.isEmpty) {
      throw const FormatException('No valid expenses in AI response.');
    }
    return results;
  }

  static String _stripCodeFences(String raw) {
    var text = raw.trim();
    if (text.startsWith('```')) {
      final firstNewline = text.indexOf('\n');
      if (firstNewline != -1) {
        text = text.substring(firstNewline + 1);
      }
      if (text.endsWith('```')) {
        text = text.substring(0, text.length - 3);
      }
    }
    return text.trim();
  }

  static int? _parseAmount(dynamic raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.round();
    if (raw is String) {
      final ascii = PersianFormatter.toEnglishDigits(raw)
          .replaceAll(',', '')
          .replaceAll('٬', '')
          .trim();
      return int.tryParse(ascii);
    }
    return null;
  }
}

