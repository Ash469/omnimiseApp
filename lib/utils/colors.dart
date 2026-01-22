import 'package:flutter/material.dart';

class AppColors {
  // ===== LIGHT MODE =====
  static const Color lightBackground = Color(0xFFFAFAFA);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightPrimary = Color(0xFF128C7E);
  static const Color lightAccent = Color(0xFF00E676);
  static const Color lightText = Color(0xFF1A1A1A);
  static const Color lightTextSecondary = Color(0xFF6B7280);
  static const Color lightBorder = Color(0xFFE5E7EB);

  // ===== DARK MODE =====
  static const Color darkBackground = Color(0xFF0A0A0A);
  static const Color darkCard = Color(0xFF1A1A1A);
  static const Color darkPrimary = Color(0xFF16A191);
  static const Color darkAccent = Color(0xFF00E676);
  static const Color darkText = Color(0xFFF5F5F5);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);
  static const Color darkBorder = Color(0xFF2D2D2D);

  // ===== GRADIENT COLORS =====
  static const List<Color> primaryGradient = [
    Color(0xFF128C7E),
    Color(0xFF0D7E71),
  ];

  static const List<Color> accentGradient = [
    Color(0xFF00E676),
    Color(0xFF00D9FF),
  ];

  static const List<Color> darkGradient = [
    Color(0xFF1A1A1A),
    Color(0xFF0A0A0A),
  ];

  // ===== GLASSMORPHISM =====
  static Color glassLight = Colors.white.withOpacity(0.1);
  static Color glassDark = Colors.black.withOpacity(0.2);

  // ===== STATUS COLORS =====
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // ===== PRIMARY COLORS =====
  static const Color primary = Color(0xFF128C7E); // Professional Teal
  static const Color primaryDark = Color(0xFF0D7E71);
  static const Color primaryLight = Color(0xFF16A191);
  static const Color accent =
      Color(0xFF00E676); // Keep accent as green if needed

  // ===== AUTH SCREEN SPECIFIC (For Designer Layouts) =====
  static const Color authVibrantGreen = Color(0xFF16E362);
  static const Color authGradientStart = Color(0xFF0D9488);
  static const Color authGradientEnd = Color(0xFF16E362);

  // ===== GRADIENT COLORS =====
  static const Color gradientStart = Color(0xFF128C7E);
  static const Color gradientEnd = Color(0xFF0D9488);

  // ===== BACKGROUND COLORS =====
  static const Color background = Color(0xFFF6F8F7);
  static const Color backgroundDark = Color(0xFF112117);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color lightGreen = Color(0xFFE0F2F1);
  static const Color Green = Color(0xFF00E676);

  // ===== TEXT COLORS =====
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textTertiary = Color(0xFF94A3B8);

  // ===== STATUS COLORS =====
  static const Color verified = Color(0xFF00E676);
  static const Color pending = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF00E676);

  // ===== UI ELEMENT COLORS =====
  static const Color divider = Color(0xFFE5E7EB);
  static const Color border = Color(0xFF128C7E);

  static const Color shadow = Color(0x14000000);

  // ===== ICON COLORS =====
  static const Color iconGray = Color(0xFF64748B);
  static const Color iconActive = Color(0xFF128C7E);

  // ===== ROLE PORTFOLIO COLORS =====
  static const Color productDesignerBg = Color(0xFFF0FDFA);
  static const Color frontendDevBg = Color(0xFFF8FAFC);

  // ===== MISSING DESIGN HELPERS COLORS =====
  static Color glassBackground = Colors.white.withOpacity(0.1);
  static Color glassBorder = Colors.white.withOpacity(0.2);

  static const Color neumorphicBase = Color(0xFFE0E5EC);
  static const Color neumorphicShadowLight = Colors.white;
  static const Color neumorphicShadowDark = Color(0xFFA3B1C6);

  static const List<Color> holoGradient = [
    Color(0xFFD602E6), // Purple
    Color(0xFF00E676), // Green
    Color(0xFF00D9FF), // Cyan
  ];
}
