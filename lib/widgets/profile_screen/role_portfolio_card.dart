import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/portfolio_model.dart';

// Replace your existing RolePortfolioCard widget
class RolePortfolioCard extends StatelessWidget {
  final PortfolioModel portfolio;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isDefault;
  final VoidCallback onSetDefault;
  final VoidCallback? onEdit;

  const RolePortfolioCard({
    super.key,
    required this.portfolio,
    required this.isSelected,
    required this.onTap,
    required this.isDefault,
    required this.onSetDefault,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    const Color kMidnight = Color(0xFF0A0F1C);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        width: 140,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? kMidnight : Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Colors.white.withOpacity(0.2)
                : Colors.white.withOpacity(0.05),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Star + Edit
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: onSetDefault,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isDefault
                          ? Colors.amber.withOpacity(0.2)
                          : Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      isDefault
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: isDefault ? Colors.amber : Colors.white38,
                      size: 14,
                    ),
                  ),
                ),
                if (isSelected && onEdit != null)
                  GestureDetector(
                    onTap: onEdit,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.edit_outlined,
                        color: Colors.white70,
                        size: 16,
                      ),
                    ),
                  ),
              ],
            ),
            const Spacer(),
            // Description
            if (portfolio.description != null &&
                portfolio.description!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  portfolio.description!,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.white54,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            // Title
            Text(
              portfolio.title,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : Colors.white70,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import '../../models/portfolio_model.dart';
// import '../../utils/colors.dart';
// import '../../utils/text_styles.dart';
//
// class RolePortfolioCard extends StatelessWidget {
//   final PortfolioModel portfolio;
//   final bool isSelected;
//   final VoidCallback onTap;
//   final bool isDefault;
//   final VoidCallback onSetDefault;
//   final VoidCallback? onEdit;
//
//   const RolePortfolioCard({
//     super.key,
//     required this.portfolio,
//     required this.isSelected,
//     required this.onTap,
//     required this.isDefault,
//     required this.onSetDefault,
//     this.onEdit,
//   });
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: 130,
//         padding: const EdgeInsets.all(14),
//         decoration: BoxDecoration(
//           color: isSelected ? AppColors.primary : Colors.white,
//           borderRadius: BorderRadius.circular(14),
//           border: Border.all(
//             color: isSelected ? AppColors.primary : AppColors.border,
//             width: 0.9,
//           ),
//           boxShadow: isSelected
//               ? [
//                   BoxShadow(
//                     color: AppColors.primary.withOpacity(0.25),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ]
//               : [
//                   const BoxShadow(
//                     color: AppColors.shadow,
//                     blurRadius: 6,
//                     offset: Offset(0, 2),
//                   ),
//                 ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 GestureDetector(
//                   onTap: onSetDefault,
//                   child: Icon(
//                     isDefault ? Icons.star : Icons.star_border,
//                     color: isDefault
//                         ? Colors.amber
//                         : (isSelected ? Colors.white : AppColors.textSecondary),
//                     size: 20,
//                   ),
//                 ),
//                 if (isSelected && onEdit != null)
//                   GestureDetector(
//                     onTap: onEdit,
//                     child: Container(
//                       padding: const EdgeInsets.all(4),
//                       decoration: BoxDecoration(
//                         color: Colors.white.withOpacity(0.2),
//                         shape: BoxShape.circle,
//                       ),
//                       child:
//                           const Icon(Icons.edit, color: Colors.white, size: 14),
//                     ),
//                   ),
//               ],
//             ),
//             const Spacer(),
//             if (portfolio.description != null &&
//                 portfolio.description!.isNotEmpty)
//               Padding(
//                 padding: const EdgeInsets.only(bottom: 4),
//                 child: Text(
//                   portfolio.description!,
//                   style: AppTextStyles.caption.copyWith(
//                     color: isSelected
//                         ? Colors.white.withOpacity(0.8)
//                         : AppColors.textSecondary,
//                     fontSize: 10,
//                   ),
//                   maxLines: 2,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ),
//             Text(
//               portfolio.title,
//               style: AppTextStyles.bodyMedium.copyWith(
//                 fontWeight: FontWeight.w600,
//                 color: isSelected ? Colors.white : AppColors.textPrimary,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
