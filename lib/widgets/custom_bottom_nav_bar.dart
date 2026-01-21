// ==================== FILE: lib/widgets/custom_bottom_nav_bar.dart =================


import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../utils/colors.dart';



class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.grey[300]!,
            offset: const Offset(8, 8),
            blurRadius: 15,
          ),
          const BoxShadow(
            color: Colors.white,
            offset: Offset(-8, -8),
            blurRadius: 15,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(5, (index) {
          return _NavItem(
            icon: _icons[index],
            label: _labels[index],
            isActive: currentIndex == index,
            onTap: () => onTap(index),
          );
        }),
      ),
    );
  }
}


const _icons = [
  Iconsax.home_2_copy,
  Iconsax.search_normal_copy,
  Iconsax.shield_tick_copy,
  Iconsax.user_square,
  Iconsax.buildings_2_copy,
];

const _labels = [
  'Home',
  'Search',
  'Verify',
  'Profile',
  'Org',
];

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? AppColors.primary.withOpacity(0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: isActive ? 26 : 24,
              color: isActive
                  ? AppColors.primary
                  : Colors.grey.shade400,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive
                    ? AppColors.primary
                    : Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}






//
// import 'package:flutter/material.dart';
// import '../utils/colors.dart';
//
// class CustomBottomNavBar extends StatelessWidget {
//   final int currentIndex;
//   final ValueChanged<int> onTap;
//
//   const CustomBottomNavBar({
//     super.key,
//     required this.currentIndex,
//     required this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 70,
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 10,
//             offset: const Offset(0, -2),
//           ),
//         ],
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceAround,
//         children: List.generate(5, (index) {
//           return _NavItem(
//             icon: _icons[index],
//             label: _labels[index],
//             isActive: currentIndex == index,
//             onTap: () => onTap(index),
//           );
//         }),
//       ),
//     );
//   }
// }
//
// const _icons = [
//   Icons.home,
//   Icons.search,
//   Icons.verified,
//   Icons.person,
//   Icons.layers,
// ];
//
// const _labels = [
//   'Home',
//   'Search',
//   'Verification',
//   'Profile',
//   'Organization',
// ];
//
// class _NavItem extends StatelessWidget {
//   final IconData icon;
//   final String label;
//   final bool isActive;
//   final VoidCallback onTap;
//
//   const _NavItem({
//     required this.icon,
//     required this.label,
//     required this.isActive,
//     required this.onTap,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           // Top active indicator
//           Container(
//             height: 3,
//             width: 26,
//             color: isActive ? AppColors.primary : Colors.transparent,
//           ),
//           const SizedBox(height: 6),
//           Icon(
//             icon,
//             size: 24,
//             color: isActive ? AppColors.primary : Colors.grey,
//           ),
//           const SizedBox(height: 4),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 11,
//               fontWeight: FontWeight.w500,
//               color: isActive ? AppColors.primary : Colors.grey,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

