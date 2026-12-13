import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/persian_formatter.dart';
import '../../../../core/widgets/app_glass_card.dart';
import '../../domain/entities/expense_category.dart';

/// Donut chart card showing category breakdown and transaction count.
class CategoryDonutCard extends StatelessWidget {
  final Map<ExpenseCategory, int> categoryTotals;
  final int transactionCount;

  const CategoryDonutCard({
    super.key,
    required this.categoryTotals,
    required this.transactionCount,
  });

  @override
  Widget build(BuildContext context) {
    final sortedEntries = categoryTotals.entries
        .where((e) => e.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final totalAmount = sortedEntries.fold<int>(0, (sum, e) => sum + e.value);

    return AppGlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          SizedBox(
            width: 118,
            height: 118,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    startDegreeOffset: -90,
                    centerSpaceRadius: 39,
                    sectionsSpace: sortedEntries.length > 1 ? 3 : 0,
                    sections: totalAmount == 0
                        ? [
                            PieChartSectionData(
                              value: 1,
                              color: Colors.white.withValues(alpha: 0.06),
                              radius: 14,
                              showTitle: false,
                            ),
                          ]
                        : sortedEntries
                            .map(
                              (entry) => PieChartSectionData(
                                value: entry.value.toDouble(),
                                color: entry.key.color,
                                radius: 14,
                                showTitle: false,
                              ),
                            )
                            .toList(),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      PersianFormatter.formatNumber(transactionCount),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                    const Text(
                      'تراکنش',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: sortedEntries.isEmpty
                ? const Text(
                    'هنوز دسته‌بندی ثبت نشده است',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textDim,
                    ),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: sortedEntries.take(4).map((entry) {
                      final pct = totalAmount > 0
                          ? ((entry.value / totalAmount) * 100).round()
                          : 0;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 9,
                                  height: 9,
                                  decoration: BoxDecoration(
                                    color: entry.key.color,
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  entry.key.label,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '${PersianFormatter.formatNumber(pct)}٪',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

