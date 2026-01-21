import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/user_model.dart';
import '../../utils/colors.dart';
import '../cards_widget.dart';

// Replace your existing ProfileHeader widget with this
class ProfileHeader extends ConsumerWidget {
  final UserModel user;

  const ProfileHeader({super.key, required this.user});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Avatar with online indicator
          GenZAvatar(
            imageUrl: user.avatarUrl ?? 'https://i.pravatar.cc/50?img=5',
            initials: user.name.substring(0, 1).toUpperCase(),
            size: 70,
            showBorder: true,
            showOnlineIndicator: true,
          ),
          const SizedBox(width: 16),
          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.username,
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.lightText,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: AppColors.accentGradient,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.verified,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  user.name,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.lightTextSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}







// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import '../../models/user_model.dart';
// import '../../utils/colors.dart';
// import '../../utils/text_styles.dart';
//
// class ProfileHeader extends ConsumerWidget {
//   final UserModel user;
//
//   const ProfileHeader({super.key, required this.user});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     return Row(
//       children: [
//         // Avatar - Clickable
//         GestureDetector(
//           child: Stack(
//             children: [
//               CircleAvatar(
//                 radius: 30,
//                 backgroundImage: user.avatarUrl != null
//                     ? NetworkImage('https://i.pravatar.cc/50?img=5')
//                     : null,
//                 backgroundColor: AppColors.primary,
//                 child: user.avatarUrl == null
//                     ? Text(
//                         user.name.substring(0, 1).toUpperCase(),
//                         style: AppTextStyles.h2.copyWith(color: Colors.white),
//                       )
//                     : null,
//               ),
//               Positioned(
//                 bottom: 0,
//                 right: 0,
//                 child: Container(
//                   width: 16,
//                   height: 16,
//                   decoration: BoxDecoration(
//                     color: AppColors.success,
//                     shape: BoxShape.circle,
//                     border: Border.all(color: Colors.white, width: 2),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(width: 12),
//         // User Info
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Text(user.username, style: AppTextStyles.h2),
//                   const SizedBox(width: 4),
//                   const Icon(Icons.verified,
//                       color: AppColors.verified, size: 20),
//                 ],
//               ),
//               Text(
//                 user.name,
//                 style: AppTextStyles.bodySmall
//                     .copyWith(color: AppColors.textSecondary),
//               ),
//               Text(
//                 user.email,
//                 style: AppTextStyles.bodySmall
//                     .copyWith(color: AppColors.textSecondary),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }
