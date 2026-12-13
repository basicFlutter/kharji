import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/persian_formatter.dart';
import '../../../../core/widgets/app_glass_card.dart';

/// Monthly expense summary hero card with today's total and top category.
class HeroSummaryCard extends StatelessWidget {
  final int monthlyTotal;
  final int todayTotal;
  final String topCategoryLabel;
  final String monthLabel;

  const HeroSummaryCard({
    super.key,
    required this.monthlyTotal,
    required this.todayTotal,
    required this.topCategoryLabel,
    required this.monthLabel,
  });

  @override
  Widget build(BuildContext context) {
    return AppGlassCard(
      borderRadius: 26,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      borderColor: AppColors.emerald.withValues(alpha: 0.28),
      gradient: LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          AppColors.emerald.withValues(alpha: 0.16),
          AppColors.bgSheet.withValues(alpha: 0.85),
        ],
        stops: const [0.0, 0.65],
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.28),
          blurRadius: 40,
          offset: const Offset(0, 20),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'مجموع هزینه‌های این ماه',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.emerald.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(
                    color: AppColors.emerald.withValues(alpha: 0.3),
                  ),
                ),
                child: Text(
                  monthLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.emeraldLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                PersianFormatter.formatNumber(monthlyTotal),
                style: const TextStyle(
                  fontSize: 31,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textMain,
                  letterSpacing: -0.5,
                  height: 1.15,
                ),
              ),
              const SizedBox(width: 7),
              const Text(
                'تومان',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.emerald,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: Colors.white.withValues(alpha: 0.07),
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _MiniStatBox(
                    label: 'خرج امروز',
                    value: PersianFormatter.formatToman(todayTotal),
                    valueColor: AppColors.textMain,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniStatBox(
                    label: 'بیشترین دسته',
                    value: topCategoryLabel,
                    valueColor: const Color(0xFFFBBF24),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _MiniStatBox({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.bgSheet.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textDim,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

