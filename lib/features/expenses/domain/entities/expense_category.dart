import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Fixed expense categories defined in the VoiceExpense PRD.
enum ExpenseCategory {
  food('خوراک', '☕', AppColors.emerald),
  transport('حمل‌ونقل', '⛽', AppColors.amber),
  shopping('خرید', '🛍️', AppColors.cyan),
  billsAndHome('قبوض و خانه', '🏠', AppColors.purple),
  health('سلامت', '💊', AppColors.rose),
  entertainment('تفریح', '🎬', AppColors.blue),
  other('سایر', '📌', AppColors.slate);

  /// Persian label persisted in SQLite and returned by the AI schema.
  final String label;

  /// Emoji icon shown in transaction cards and review rows.
  final String emoji;

  /// Accent color used in donut chart segments and category badges.
  final Color color;

  const ExpenseCategory(this.label, this.emoji, this.color);

  /// Translucent badge background matching the category [color].
  Color get badgeBackground => color.withValues(alpha: 0.16);

  /// Resolves a category from a Persian [rawLabel], falling back to [other].
  static ExpenseCategory fromLabel(String? rawLabel) {
    if (rawLabel == null || rawLabel.trim().isEmpty) {
      return ExpenseCategory.other;
    }
    final normalized = _normalize(rawLabel);
    for (final category in ExpenseCategory.values) {
      if (_normalize(category.label) == normalized) {
        return category;
      }
    }
    return ExpenseCategory.other;
  }

  static String _normalize(String value) {
    return value
        .trim()
        .replaceAll('\u200c', '')
        .replaceAll(' ', '')
        .replaceAll('ي', 'ی')
        .replaceAll('ك', 'ک');
  }
}

