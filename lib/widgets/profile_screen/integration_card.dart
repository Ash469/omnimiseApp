import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';

class IntegrationRow extends StatelessWidget {
  final String name;
  final bool isLive;

  const IntegrationRow({
    super.key,
    required this.name,
    required this.isLive,
  });

  IconData _getIcon() {
    switch (name.toLowerCase()) {
      case 'github':
        return Icons.code_rounded;
      case 'leetcode':
        return Icons.terminal_rounded;
      case 'codeforces':
        return Icons.bar_chart_rounded;
      default:
        return Icons.link_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white,
            Colors.grey.shade50,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isLive
              ? AppColors.success.withOpacity(0.3)
              : AppColors.lightBorder,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Icon Container
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isLive
                    ? [
                  AppColors.success,
                  AppColors.success.withOpacity(0.7),
                ]
                    : [
                  Colors.grey.shade300,
                  Colors.grey.shade400,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getIcon(),
              size: 22,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 14),

          // Name
          Expanded(
            child: Text(
              name,
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.lightText,
              ),
            ),
          ),

          // Status Badge
          if (isLive)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.success,
                    AppColors.success.withOpacity(0.8),
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.success.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'LIVE',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.grey.shade300,
                  width: 1,
                ),
              ),
              child: Text(
                'CONNECT',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey.shade600,
                  letterSpacing: 0.5,
                ),
              ),
            ),
        ],
      ),
    );
  }
}





// class IntegrationRow extends StatelessWidget {
//   final String name;
//   final bool isLive;
//
//   const IntegrationRow({
//     super.key,
//     required this.name,
//     required this.isLive,
//   });
//
//   IconData _getIcon() {
//     switch (name.toLowerCase()) {
//       case 'github':
//         return Icons.catching_pokemon; // closest clean GitHub-style icon
//       case 'leetcode':
//         return Icons.code;
//       case 'codeforces':
//         return Icons.bar_chart_rounded;
//       default:
//         return Icons.link;
//     }
//   }
//
//   Color _getIconBg() {
//     switch (name.toLowerCase()) {
//       case 'github':
//         return const Color(0xFFEFF6F6);
//       case 'leetcode':
//         return const Color(0xFFF4F6FB);
//       case 'codeforces':
//         return const Color(0xFFF4F6FB);
//       default:
//         return AppColors.lightGreen;
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: Colors.grey.withOpacity(0.5)),
//       ),
//       child: Row(
//         children: [
//           Container(
//             width: 40,
//             height: 40,
//             decoration: BoxDecoration(
//               color: _getIconBg(),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Icon(
//               _getIcon(),
//               size: 20,
//               color: AppColors.primary,
//             ),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               name,
//               style: AppTextStyles.bodyMedium.copyWith(
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//           if (isLive)
//             Row(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Container(
//                   width: 6,
//                   height: 6,
//                   decoration: const BoxDecoration(
//                     color: Colors.green,
//                     shape: BoxShape.circle,
//                   ),
//                 ),
//                 const SizedBox(width: 6),
//                 Text(
//                   'LIVE',
//                   style: AppTextStyles.caption.copyWith(
//                     color: Colors.green,
//                     fontWeight: FontWeight.w600,
//                     fontSize: 11,
//                   ),
//                 ),
//               ],
//             )
//           else
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(20),
//                 border: Border.all(
//                   color: AppColors.border.withOpacity(0.6),
//                 ),
//               ),
//               child: Text(
//                 'CONNECT',
//                 style: AppTextStyles.caption.copyWith(
//                   color: AppColors.textTertiary,
//                   fontWeight: FontWeight.w600,
//                   fontSize: 11,
//                   letterSpacing: 0.6,
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }
