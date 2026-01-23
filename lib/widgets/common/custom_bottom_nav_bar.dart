import 'package:flutter/material.dart';
import 'package:flutter_neumorphic_plus/flutter_neumorphic.dart';
import 'package:google_fonts/google_fonts.dart';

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
      height: 75,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Neumorphic(
        style: NeumorphicStyle(
          depth: 8,
          intensity: 0.65,
          surfaceIntensity: 0.15,
          boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(30)),
          color: const Color(0xFFE8EBF0),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                icon: Icons.home_rounded,
                label: 'Home',
                index: 0,
              ),
              _buildNavItem(
                icon: Icons.verified_user_rounded,
                label: 'Verify',
                index: 1,
              ),
              _buildCenterButton(),
              _buildNavItem(
                icon: Icons.person_rounded,
                label: 'Portfolio',
                index: 2,
              ),
              _buildNavItem(
                icon: Icons.settings_rounded,
                label: 'Profile',
                index: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isActive = currentIndex == index;
    final activeColor = const Color(0xFF4CAF50);
    final inactiveColor = Colors.grey.shade400;

    return GestureDetector(
      onTap: () => onTap(index),
      child: Neumorphic(
        style: NeumorphicStyle(
          depth: isActive ? -4 : 0,
          intensity: 0.6,
          surfaceIntensity: 0.15,
          boxShape: NeumorphicBoxShape.roundRect(BorderRadius.circular(20)),
          color: const Color(0xFFE8EBF0),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 22,
                color: isActive ? activeColor : inactiveColor,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  color: isActive ? activeColor : inactiveColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCenterButton() {
    return GestureDetector(
      onTap: () => onTap(4), // Special index for add button
      child: Neumorphic(
        style: NeumorphicStyle(
          depth: 6,
          intensity: 0.7,
          surfaceIntensity: 0.2,
          boxShape: const NeumorphicBoxShape.circle(),
          color: const Color(0xFF4CAF50).withOpacity(0.2),
        ),
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [
                const Color(0xFF4CAF50).withOpacity(0.3),
                const Color(0xFF4CAF50).withOpacity(0.15),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Icon(
            Icons.add_rounded,
            size: 28,
            color: Color(0xFF4CAF50),
          ),
        ),
      ),
    );
  }
}
