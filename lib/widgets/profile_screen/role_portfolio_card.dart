import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../models/portfolio_model.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';

class RolePortfolioCard extends StatelessWidget {
  final PortfolioModel portfolio;
  final bool isSelected;
  final VoidCallback onTap;

  const RolePortfolioCard({
    super.key,
    required this.portfolio,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 130,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: 0.9,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  const BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (isSelected)
                  const Icon(Icons.check_circle, color: Colors.white, size: 18),
                Text(
                  '${portfolio.educationIds.length + portfolio.experienceIds.length + portfolio.projectIds.length} ITEMS',
                  style: AppTextStyles.caption.copyWith(
                    color: isSelected ? Colors.white70 : AppColors.textTertiary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Text(
              portfolio.title,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}





// import 'package:flutter/material.dart';
// import '../../models/portfolio_model.dart';
// import '../../utils/colors.dart';
// import '../../utils/text_styles.dart';
//
// class RolePortfolioCard extends StatelessWidget {
//   final PortfolioModel portfolio;
//
//   const RolePortfolioCard({super.key, required this.portfolio});
//
//   @override
//   Widget build(BuildContext context) {
//     final bool isPrimary = portfolio.isDefault;
//     final Color bgColor = isPrimary ? AppColors.productDesignerBg : AppColors.frontendDevBg;
//     final Color textColor = isPrimary ? Colors.white : AppColors.textPrimary;
//
//     return Container(
//       width: 160,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: bgColor,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: isPrimary
//             ? [
//           BoxShadow(
//             color: AppColors.primary.withOpacity(0.3),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ]
//             : null,
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               if (isPrimary)
//                 const Icon(Icons.check_circle, color: Colors.white, size: 20),
//               Text(
//                 '${portfolio.itemsCount}ITEMS',
//                 style: AppTextStyles.caption.copyWith(
//                   color: isPrimary ? Colors.white70 : AppColors.textTertiary,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//             ],
//           ),
//           const Spacer(),
//           Text(
//             portfolio.name,
//             style: AppTextStyles.h3.copyWith(
//               color: textColor,
//               fontSize: 16,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }