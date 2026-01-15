import 'package:flutter/material.dart';
import '../../models/portfolio_model.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';

class RolePortfolioCard extends StatelessWidget {
  final PortfolioModel portfolio;

  const RolePortfolioCard({super.key, required this.portfolio});

  @override
  Widget build(BuildContext context) {
    final bool isPrimary = portfolio.isDefault;
    final Color bgColor = isPrimary ? AppColors.productDesignerBg : AppColors.frontendDevBg;
    final Color textColor = isPrimary ? Colors.white : AppColors.textPrimary;

    return Container(
      width: 160,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isPrimary
            ? [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (isPrimary)
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
              Text(
                '${portfolio.itemsCount}ITEMS',
                style: AppTextStyles.caption.copyWith(
                  color: isPrimary ? Colors.white70 : AppColors.textTertiary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            portfolio.name,
            style: AppTextStyles.h3.copyWith(
              color: textColor,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}