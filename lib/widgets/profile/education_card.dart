import 'package:flutter/material.dart';
import '../../models/education_model.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../screens/edit_education_screen.dart';

class EducationCard extends StatelessWidget {
  final EducationModel education;
  final VoidCallback? onTap;

  const EducationCard({
    super.key,
    required this.education,
    this.onTap,
  });

  String _formatDateRange() {
    final startYear = education.startYear.toString();
    if (education.endYear == null) {
      return '$startYear — Present';
    }
    final endYear = education.endYear.toString();
    return '$startYear — $endYear';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EditEducationScreen(education: education),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border.withOpacity(0.5), width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // School Logo Placeholder
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.lightGreen,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.school, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 12),
            // Education Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    education.school,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (education.degree != null || education.fieldOfStudy != null) ...[
                    Text(
                      [education.degree, education.fieldOfStudy]
                          .where((e) => e != null && e.isNotEmpty)
                          .join(', '),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    _formatDateRange(),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textTertiary,
                      fontSize: 11,
                    ),
                  ),
                  if (education.grade != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Grade: ${education.grade}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.lightGreen,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      'VERIFIED',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Edit Icon
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditEducationScreen(education: education),
                  ),
                );
              },
              icon: const Icon(Icons.edit_outlined, color: AppColors.iconGray, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}


// import 'package:flutter/material.dart';
// import '../../models/education_model.dart';
// import '../../utils/colors.dart';
// import '../../utils/text_styles.dart';
//
// class EducationCard extends StatelessWidget {
//   final EducationModel education;
//   final VoidCallback? onTap;
//
//   const EducationCard({
//     super.key,
//     required this.education,
//     this.onTap,
//   });
//
//   String _formatDateRange() {
//     final startYear = education.startYear.toString();
//     if (education.endYear == null) {
//       return '$startYear – Present';
//     }
//     final endYear = education.endYear.toString();
//     return '$startYear – $endYear';
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//         ),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // School Logo Placeholder
//             Container(
//               width: 50,
//               height: 50,
//               decoration: BoxDecoration(
//                 color: AppColors.lightGreen,
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: const Icon(Icons.school, color: AppColors.primary, size: 24),
//             ),
//             const SizedBox(width: 12),
//             // Education Details
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     education.school,
//                     style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
//                   ),
//                   const SizedBox(height: 4),
//                   if (education.degree != null || education.fieldOfStudy != null) ...[
//                     Text(
//                       [education.degree, education.fieldOfStudy]
//                           .where((e) => e != null && e.isNotEmpty)
//                           .join(', '),
//                       style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
//                     ),
//                     const SizedBox(height: 4),
//                   ],
//                   Text(
//                     _formatDateRange(),
//                     style: AppTextStyles.caption.copyWith(color: AppColors.textTertiary),
//                   ),
//                   if (education.grade != null) ...[
//                     const SizedBox(height: 4),
//                     Text(
//                       'Grade: ${education.grade}',
//                       style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
//                     ),
//                   ],
//                   const SizedBox(height: 8),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                     decoration: BoxDecoration(
//                       color: AppColors.lightGreen,
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                     child: Text(
//                       'VERIFIED',
//                       style: AppTextStyles.caption.copyWith(
//                         color: AppColors.primary,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             // Edit Icon
//             IconButton(
//               onPressed: onTap,
//               icon: const Icon(Icons.edit_outlined, color: AppColors.iconGray, size: 20),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }