// ==================== FILE: lib/widgets/custom_bottom_nav_bar.dart ====================
// import 'package:flutter/material.dart';
//
// import '../utils/colors.dart';
// import '../utils/text_styles.dart';
//
// class CustomBottomNavBar extends StatelessWidget {
//   final int currentIndex;
//   final Function(int) onTap;
//
//   const CustomBottomNavBar({
//     Key? key,
//     required this.currentIndex,
//     required this.onTap,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadow,
//             blurRadius: 8,
//             offset: Offset(0, -2),
//           ),
//         ],
//       ),
//       child: SafeArea(
//         child: Padding(
//           padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: [
//               _NavItem(
//                 icon: Icons.home,
//                 label: 'Home',
//                 isActive: currentIndex == 0,
//                 onTap: () => onTap(0),
//               ),
//               _NavItem(
//                 icon: Icons.search,
//                 label: 'Search',
//                 isActive: currentIndex == 1,
//                 onTap: () => onTap(1),
//               ),
//               _NavItem(
//                 icon: Icons.verified_outlined,
//                 label: 'Verification',
//                 isActive: currentIndex == 2,
//                 onTap: () => onTap(2),
//               ),
//               _NavItem(
//                 icon: Icons.person,
//                 label: 'Profile',
//                 isActive: currentIndex == 3,
//                 onTap: () => onTap(3),
//               ),
//               _NavItem(
//                 icon: Icons.layers,
//                 label: 'Organization',
//                 isActive: currentIndex == 4,
//                 onTap: () => onTap(4),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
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





import 'package:flutter/material.dart';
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
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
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
  Icons.home,
  Icons.search,
  Icons.verified,
  Icons.person,
  Icons.layers,
];

const _labels = [
  'Home',
  'Search',
  'Verification',
  'Profile',
  'Organization',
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Top active indicator
          Container(
            height: 3,
            width: 26,
            color: isActive ? AppColors.primary : Colors.transparent,
          ),
          const SizedBox(height: 6),
          Icon(
            icon,
            size: 24,
            color: isActive ? AppColors.primary : Colors.grey,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isActive ? AppColors.primary : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}

