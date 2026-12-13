import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/persian_formatter.dart';
import '../../../../core/widgets/app_bottom_sheet_shell.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';

/// Bottom sheet allowing quick edits to AI-extracted expenses before saving.
class ReviewExpensesSheet extends StatefulWidget {
  final List<Expense> initialExpenses;

  const ReviewExpensesSheet({
    super.key,
    required this.initialExpenses,
  });

  /// Opens the review sheet and returns confirmed [Expense] items, or `null`.
  static Future<List<Expense>?> show(
    BuildContext context, {
    required List<Expense> expenses,
  }) {
    return showModalBottomSheet<List<Expense>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ReviewExpensesSheet(initialExpenses: expenses),
    );
  }

  @override
  State<ReviewExpensesSheet> createState() => _ReviewExpensesSheetState();
}

class _ReviewExpensesSheetState extends State<ReviewExpensesSheet> {
  late List<_EditableExpense> _items;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _items = widget.initialExpenses.map(_EditableExpense.fromExpense).toList();
  }

  @override
  void dispose() {
    for (final item in _items) {
      item.dispose();
    }
    super.dispose();
  }

  void _removeAt(int index) {
    setState(() {
      final removed = _items.removeAt(index);
      removed.dispose();
      _validationError = null;
    });
    if (_items.isEmpty) {
      Navigator.of(context).pop();
    }
  }

  void _confirmAll() {
    final confirmed = <Expense>[];
    for (final item in _items) {
      final title = item.titleController.text.trim();
      final rawAmount = PersianFormatter.toEnglishDigits(
        item.amountController.text,
      ).replaceAll(',', '').trim();
      final amount = int.tryParse(rawAmount);

      if (title.isEmpty || amount == null || amount <= 0) {
        setState(() {
          _validationError =
              'لطفاً عنوان و مبلغ معتبر (بزرگ‌تر از صفر) برای همه ردیف‌ها وارد کنید.';
        });
        return;
      }

      confirmed.add(
        Expense(
          title: title,
          amount: amount,
          category: item.category,
          createdAt: item.createdAt,
        ),
      );
    }

    Navigator.of(context).pop(confirmed);
  }

  @override
  Widget build(BuildContext context) {
    return AppBottomSheetShell(
      title: 'تایید هزینه‌های استخراج‌شده',
      badgeText: 'Native Audio AI',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...List.generate(_items.length, (index) {
            final item = _items[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.bgSurface.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: item.titleController,
                          hintText: 'عنوان هزینه',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Material(
                        color: AppColors.rose.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          onTap: () => _removeAt(index),
                          borderRadius: BorderRadius.circular(10),
                          child: const SizedBox(
                            width: 36,
                            height: 36,
                            child: Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: AppColors.roseLight,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: item.amountController,
                          keyboardType: TextInputType.number,
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.left,
                          hintText: 'مبلغ (تومان)',
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<ExpenseCategory>(
                          initialValue: item.category,
                          dropdownColor: AppColors.bgSheet,
                          isExpanded: true,
                          style: const TextStyle(
                            color: AppColors.textMain,
                            fontSize: 12.5,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor:
                                AppColors.bgSheet.withValues(alpha: 0.85),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 10,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: AppColors.slate.withValues(alpha: 0.2),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: AppColors.slate.withValues(alpha: 0.2),
                              ),
                            ),
                          ),
                          items: ExpenseCategory.values
                              .map(
                                (cat) => DropdownMenuItem(
                                  value: cat,
                                  child: Text(
                                    '${cat.emoji} ${cat.label}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => item.category = value);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
          if (_validationError != null) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                _validationError!,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.roseLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
          const SizedBox(height: 4),
          AppPrimaryButton(
            label: 'ذخیره همه در دیتابیس ✓',
            onPressed: _confirmAll,
          ),
        ],
      ),
    );
  }
}

class _EditableExpense {
  final TextEditingController titleController;
  final TextEditingController amountController;
  final DateTime createdAt;
  ExpenseCategory category;

  _EditableExpense({
    required this.titleController,
    required this.amountController,
    required this.category,
    required this.createdAt,
  });

  factory _EditableExpense.fromExpense(Expense expense) {
    return _EditableExpense(
      titleController: TextEditingController(text: expense.title),
      amountController: TextEditingController(text: expense.amount.toString()),
      category: expense.category,
      createdAt: expense.createdAt,
    );
  }

  void dispose() {
    titleController.dispose();
    amountController.dispose();
  }
}

