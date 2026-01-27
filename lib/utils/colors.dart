import 'package:flutter/material.dart';

class AppColors {
  // ===== PRIMARY DARK THEME COLORS =====
  static const Color darkBackground = Color(0xFF0A0F1C); // Main dark background
  static const Color neonYellow = Color(0xFFDFFF00); // Neon yellow accent
  static const Color vibrantPurple = Color(0xFFA020F0); // Purple accent

  // ===== LIGHT MODE =====
  static const Color lightBackground = Color(0xFFFAFAFA);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightPrimary = Color(0xFFA020F0);
  static const Color lightAccent = Color(0xFFDFFF00);
  static const Color lightText = Color(0xFF1A1A1A);
  static const Color lightTextSecondary = Color(0xFF6B7280);
  static const Color lightBorder = Color(0xFFE5E7EB);

  // ===== DARK MODE =====
  static const Color darkCard = Color(0xFF1A1A2E);
  static const Color darkPrimary = Color(0xFFA020F0);
  static const Color darkAccent = Color(0xFFDFFF00);
  static const Color darkText = Color(0xFFF5F5F5);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);
  static const Color darkBorder = Color(0xFF2D2D2D);

  // ===== GRADIENT COLORS =====
  static const List<Color> primaryGradient = [
    Color(0xFFA020F0),
    Color(0xFF8B1AC7),
  ];

  static const List<Color> accentGradient = [
    Color(0xFFDFFF00),
    Color(0xFFFFFF00),
  ];

  static const List<Color> darkGradient = [
    Color(0xFF0A0F1C),
    Color(0xFF1A1A2E),
  ];

  // ===== GLASSMORPHISM =====
  static Color glassLight = Colors.white.withOpacity(0.1);
  static Color glassDark = const Color(0xFF0A0F1C).withOpacity(0.4);

  // ===== STATUS COLORS =====
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // ===== PRIMARY COLORS =====
  static const Color primary = Color(0xFFA020F0); // Purple
  static const Color primaryDark = Color(0xFF8B1AC7);
  static const Color primaryLight = Color(0xFFB040FF);
  static const Color accent = Color(0xFFDFFF00); // Neon Yellow

  // ===== AUTH SCREEN SPECIFIC =====
  static const Color authVibrantGreen = Color(0xFFDFFF00);
  static const Color authGradientStart = Color(0xFFA020F0);
  static const Color authGradientEnd = Color(0xFFD1E17E);

  // ===== GRADIENT COLORS =====
  static const Color gradientStart = Color(0xFFA020F0);
  static const Color gradientEnd = Color(0xFFDFFF00);

  // ===== BACKGROUND COLORS =====
  static const Color background = Color(0xFF0A0F1C);
  static const Color backgroundDark = Color(0xFF0A0F1C);
  static const Color cardBackground = Color(0xFFDFFF00);
  static const Color lightGreen = Color(0xFFF5FFE6);
  static const Color Green = Color(0xFFDFFF00);

  // ===== TEXT COLORS =====
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color textTertiary = Color(0xFF808080);
  static const Color textDark = Color(0xFF0A0F1C);

  // ===== STATUS COLORS =====
  static const Color verified = Color(0xFFDFFF00);
  static const Color pending = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF48ED07);

  // ===== UI ELEMENT COLORS =====
  static const Color divider = Color(0xFF2D2D3D);
  static const Color border = Color(0xFFA020F0);
  static const Color shadow = Color(0x14000000);

  // ===== ICON COLORS =====
  static const Color iconGray = Color(0xFF64748B);
  static const Color iconActive = Color(0xFFA020F0);

  // ===== ROLE PORTFOLIO COLORS =====
  static const Color productDesignerBg = Color(0xFF1A1A2E);
  static const Color frontendDevBg = Color(0xFF1A1A2E);

  // ===== GLASSMORPHISM ENHANCED =====
  static Color glassBackground = const Color(0xFF0A0F1C).withOpacity(0.3);
  static Color glassBorder = const Color(0xFFA020F0).withOpacity(0.3);

  // ===== NEUMORPHIC =====
  static const Color neumorphicBase = Color(0xFF0A0F1C);
  static const Color neumorphicShadowLight = Color(0xFF1A1A2E);
  static const Color neumorphicShadowDark = Color(0xFF050812);

  // ===== HOLOGRAPHIC GRADIENTS =====
  static const Color holoGradient = Color(0xFF0A0F1C);

  // ===== GEN Z VIBRANT GRADIENTS =====
  static const List<Color> sunsetGradient = [
    Color(0xFFA020F0),
    Color(0xFFDFFF00),
    Color(0xFFFF6BCB),
  ];

  static const List<Color> oceanGradient = [
    Color(0xFFA020F0),
    Color(0xFF00F2FE),
    Color(0xFFDFFF00),
  ];

  static const List<Color> purpleHazeGradient = [
    Color(0xFFA020F0),
    Color(0xFF7B10D0),
    Color(0xFF5A00B0),
  ];

  static const List<Color> neonGradient = [
    Color(0xFFDFFF00),
    Color(0xFFFFFF00),
  ];

  static const List<Color> fireGradient = [
    Color(0xFFA020F0),
    Color(0xFFFF00FF),
    Color(0xFFDFFF00),
  ];

  // ===== MESH GRADIENTS =====
  static const List<Color> meshGradient1 = [
    Color(0xFFA020F0),
    Color(0xFF8B1AC7),
    Color(0xFFDFFF00),
    Color(0xFFB040FF),
  ];

  static const List<Color> meshGradient2 = [
    Color(0xFFDFFF00),
    Color(0xFFA020F0),
    Color(0xFF00D9F5),
    Color(0xFF1A1A2E),
  ];

  // ===== GLASSMORPHISM COLORS =====
  static Color glassWhite = Colors.white.withOpacity(0.1);
  static Color glassBlack = const Color(0xFF0A0F1C).withOpacity(0.5);
  static Color glassTint = const Color(0xFFA020F0).withOpacity(0.1);

  static Color frostedLight = Colors.white.withOpacity(0.1);
  static Color frostedDark = const Color(0xFF0A0F1C).withOpacity(0.7);

  static Color glassBorderLight = const Color(0xFFDFFF00).withOpacity(0.3);
  static Color glassBorderDark = const Color(0xFFA020F0).withOpacity(0.2);

  // ===== ANIMATED GRADIENTS =====
  static const List<Color> animatedGradient1 = [
    Color(0xFFA020F0),
    Color(0xFFB040FF),
    Color(0xFFDFFF00),
  ];

  static const List<Color> animatedGradient2 = [
    Color(0xFFDFFF00),
    Color(0xFFFFFF00),
    Color(0xFFA020F0),
  ];

  // ===== CARD GRADIENT OVERLAYS =====
  static List<Color> cardGradientOverlay = [
    const Color(0xFFA020F0).withOpacity(0.05),
    const Color(0xFFDFFF00).withOpacity(0.1),
  ];

  static List<Color> cardGradientOverlayDark = [
    const Color(0xFFA020F0).withOpacity(0.15),
    const Color(0xFFDFFF00).withOpacity(0.1),
  ];

  // ===== AUTH CARD BORDER GRADIENT =====
  static List<Color> authCardBorderGradient = [
    const Color(0xFF9ACD32).withOpacity(0.3),
    const Color(0xFF9ACD32).withOpacity(0.1),
    const Color(0xFF9ACD32).withOpacity(0.05),
    const Color(0xFF9ACD32).withOpacity(0.1),
    const Color(0xFF9ACD32).withOpacity(0.3),
  ];
}



// import 'package:flutter/material.dart';
//
// class AppColors {
//   // ===== PRIMARY DARK THEME COLORS =====
//   static const Color darkBackground = Color(0xFF0A0F1C); // Main dark background
//   static const Color neonYellow = Color(0xFFDFFF00); // Neon yellow accent
//   static const Color vibrantPurple = Color(0xFFA020F0); // Purple accent
//
//   // ===== LIGHT MODE =====
//   static const Color lightBackground = Color(0xFFFAFAFA);
//   static const Color lightCard = Color(0xFFFFFFFF);
//   static const Color lightPrimary = Color(0xFFA020F0);
//   static const Color lightAccent = Color(0xFFDFFF00);
//   static const Color lightText = Color(0xFF1A1A1A);
//   static const Color lightTextSecondary = Color(0xFF6B7280);
//   static const Color lightBorder = Color(0xFFE5E7EB);
//
//   // ===== DARK MODE =====
//   static const Color darkCard = Color(0xFF1A1A2E);
//   static const Color darkPrimary = Color(0xFFA020F0);
//   static const Color darkAccent = Color(0xFFDFFF00);
//   static const Color darkText = Color(0xFFF5F5F5);
//   static const Color darkTextSecondary = Color(0xFF9CA3AF);
//   static const Color darkBorder = Color(0xFF2D2D2D);
//
//   // ===== GRADIENT COLORS =====
//   static const List<Color> primaryGradient = [
//     Color(0xFFA020F0),
//     Color(0xFF8B1AC7),
//   ];
//
//   static const List<Color> accentGradient = [
//     Color(0xFFDFFF00),
//     Color(0xFFFFFF00),
//   ];
//
//   static const List<Color> darkGradient = [
//     Color(0xFF0A0F1C),
//     Color(0xFF1A1A2E),
//   ];
//
//   // ===== GLASSMORPHISM =====
//   static Color glassLight = Colors.white.withOpacity(0.1);
//   static Color glassDark = const Color(0xFF0A0F1C).withOpacity(0.4);
//
//   // ===== STATUS COLORS =====
//   static const Color warning = Color(0xFFF59E0B);
//   static const Color info = Color(0xFF3B82F6);
//
//   // ===== PRIMARY COLORS =====
//   static const Color primary = Color(0xFFA020F0); // Purple
//   static const Color primaryDark = Color(0xFF8B1AC7);
//   static const Color primaryLight = Color(0xFFB040FF);
//   static const Color accent = Color(0xFFDFFF00); // Neon Yellow
//
//   // ===== AUTH SCREEN SPECIFIC =====
//   static const Color authVibrantGreen = Color(0xFFDFFF00);
//   static const Color authGradientStart = Color(0xFFA020F0);
//   static const Color authGradientEnd = Color(0xFFD1E17E);
//
//   // ===== GRADIENT COLORS =====
//   static const Color gradientStart = Color(0xFFA020F0);
//   static const Color gradientEnd = Color(0xFFDFFF00);
//
//   // ===== BACKGROUND COLORS =====
//   static const Color background = Color(0xFF0A0F1C);
//   static const Color backgroundDark = Color(0xFF0A0F1C);
//   static const Color cardBackground = Color(0xFFDFFF00);
//   static const Color lightGreen = Color(0xFFF5FFE6);
//   static const Color Green = Color(0xFFDFFF00);
//
//   // ===== TEXT COLORS =====
//   static const Color textPrimary = Color(0xFFFFFFFF);
//   static const Color textSecondary = Color(0xFFB0B0B0);
//   static const Color textTertiary = Color(0xFF808080);
//   static const Color textDark = Color(0xFF0A0F1C);
//
//   // ===== STATUS COLORS =====
//   static const Color verified = Color(0xFFDFFF00);
//   static const Color pending = Color(0xFFF59E0B);
//   static const Color error = Color(0xFFEF4444);
//   static const Color success = Color(0xFF48ED07);
//
//   // ===== UI ELEMENT COLORS =====
//   static const Color divider = Color(0xFF2D2D3D);
//   static const Color border = Color(0xFFA020F0);
//   static const Color shadow = Color(0x14000000);
//
//   // ===== ICON COLORS =====
//   static const Color iconGray = Color(0xFF64748B);
//   static const Color iconActive = Color(0xFFA020F0);
//
//   // ===== ROLE PORTFOLIO COLORS =====
//   static const Color productDesignerBg = Color(0xFF1A1A2E);
//   static const Color frontendDevBg = Color(0xFF1A1A2E);
//
//   // ===== GLASSMORPHISM ENHANCED =====
//   static Color glassBackground = const Color(0xFF0A0F1C).withOpacity(0.3);
//   static Color glassBorder = const Color(0xFFA020F0).withOpacity(0.3);
//
//   // ===== NEUMORPHIC =====
//   static const Color neumorphicBase = Color(0xFF0A0F1C);
//   static const Color neumorphicShadowLight = Color(0xFF1A1A2E);
//   static const Color neumorphicShadowDark = Color(0xFF050812);
//
//   // ===== HOLOGRAPHIC GRADIENTS =====
//   static const Color holoGradient = Color(0xFF0A0F1C);
//
//   // ===== GEN Z VIBRANT GRADIENTS =====
//   static const List<Color> sunsetGradient = [
//     Color(0xFFA020F0),
//     Color(0xFFDFFF00),
//     Color(0xFFFF6BCB),
//   ];
//
//   static const List<Color> oceanGradient = [
//     Color(0xFFA020F0),
//     Color(0xFF00F2FE),
//     Color(0xFFDFFF00),
//   ];
//
//   static const List<Color> purpleHazeGradient = [
//     Color(0xFFA020F0),
//     Color(0xFF7B10D0),
//     Color(0xFF5A00B0),
//   ];
//
//   static const List<Color> neonGradient = [
//     Color(0xFFDFFF00),
//     Color(0xFFFFFF00),
//   ];
//
//   static const List<Color> fireGradient = [
//     Color(0xFFA020F0),
//     Color(0xFFFF00FF),
//     Color(0xFFDFFF00),
//   ];
//
//   // ===== MESH GRADIENTS =====
//   static const List<Color> meshGradient1 = [
//     Color(0xFFA020F0),
//     Color(0xFF8B1AC7),
//     Color(0xFFDFFF00),
//     Color(0xFFB040FF),
//   ];
//
//   static const List<Color> meshGradient2 = [
//     Color(0xFFDFFF00),
//     Color(0xFFA020F0),
//     Color(0xFF00D9F5),
//     Color(0xFF1A1A2E),
//   ];
//
//   // ===== GLASSMORPHISM COLORS =====
//   static Color glassWhite = Colors.white.withOpacity(0.1);
//   static Color glassBlack = const Color(0xFF0A0F1C).withOpacity(0.5);
//   static Color glassTint = const Color(0xFFA020F0).withOpacity(0.1);
//
//   static Color frostedLight = Colors.white.withOpacity(0.1);
//   static Color frostedDark = const Color(0xFF0A0F1C).withOpacity(0.7);
//
//   static Color glassBorderLight = const Color(0xFFDFFF00).withOpacity(0.3);
//   static Color glassBorderDark = const Color(0xFFA020F0).withOpacity(0.2);
//
//   // ===== ANIMATED GRADIENTS =====
//   static const List<Color> animatedGradient1 = [
//     Color(0xFFA020F0),
//     Color(0xFFB040FF),
//     Color(0xFFDFFF00),
//   ];
//
//   static const List<Color> animatedGradient2 = [
//     Color(0xFFDFFF00),
//     Color(0xFFFFFF00),
//     Color(0xFFA020F0),
//   ];
//
//   // ===== CARD GRADIENT OVERLAYS =====
//   static List<Color> cardGradientOverlay = [
//     const Color(0xFFA020F0).withOpacity(0.05),
//     const Color(0xFFDFFF00).withOpacity(0.1),
//   ];
//
//   static List<Color> cardGradientOverlayDark = [
//     const Color(0xFFA020F0).withOpacity(0.15),
//     const Color(0xFFDFFF00).withOpacity(0.1),
//   ];
// }












// import 'package:flutter/material.dart';
//
// class AppColors {
//   // ===== LIGHT MODE =====
//   static const Color lightBackground = Color(0xFFFAFAFA);
//   static const Color lightCard = Color(0xFFFFFFFF);
//   static const Color lightPrimary = Color(0xFF128C7E);
//   static const Color lightAccent = Color(0xFF00E676);
//   static const Color lightText = Color(0xFF1A1A1A);
//   static const Color lightTextSecondary = Color(0xFF6B7280);
//   static const Color lightBorder = Color(0xFFE5E7EB);
//
//   // ===== DARK MODE =====
//   static const Color darkBackground = Color(0xFF0A0A0A);
//   static const Color darkCard = Color(0xFF1A1A1A);
//   static const Color darkPrimary = Color(0xFF16A191);
//   static const Color darkAccent = Color(0xFF00E676);
//   static const Color darkText = Color(0xFFF5F5F5);
//   static const Color darkTextSecondary = Color(0xFF9CA3AF);
//   static const Color darkBorder = Color(0xFF2D2D2D);
//
//   // ===== GRADIENT COLORS =====
//   static const List<Color> primaryGradient = [
//     Color(0xFF128C7E),
//     Color(0xFF0D7E71),
//   ];
//
//   static const List<Color> accentGradient = [
//     Color(0xFF00E676),
//     Color(0xFF00D9FF),
//   ];
//
//   static const List<Color> darkGradient = [
//     Color(0xFF1A1A1A),
//     Color(0xFF0A0A0A),
//   ];
//
//   // ===== GLASSMORPHISM =====
//   static Color glassLight = Colors.white.withOpacity(0.1);
//   static Color glassDark = Colors.black.withOpacity(0.2);
//
//   // ===== STATUS COLORS =====
//   static const Color warning = Color(0xFFF59E0B);
//   static const Color info = Color(0xFF3B82F6);
//
//   // ===== PRIMARY COLORS =====
//   static const Color primary = Color(0xFF128C7E); // Professional Teal
//   static const Color primaryDark = Color(0xFF0D7E71);
//   static const Color primaryLight = Color(0xFF16A191);
//   static const Color accent =
//       Color(0xFF00E676); // Keep accent as green if needed
//
//   // ===== AUTH SCREEN SPECIFIC (For Designer Layouts) =====
//   static const Color authVibrantGreen = Color(0xFF16E362);
//   static const Color authGradientStart = Color(0xFF0D9488);
//   static const Color authGradientEnd = Color(0xFF16E362);
//
//   // ===== GRADIENT COLORS =====
//   static const Color gradientStart = Color(0xFF128C7E);
//   static const Color gradientEnd = Color(0xFF0D9488);
//
//   // ===== BACKGROUND COLORS =====
//   static const Color background = Color(0xFF0A0F1C);
//   static const Color backgroundDark = Color(0xFF0A0F1C);
//   static const Color cardBackground = Color(0xFFDFFF00);
//   static const Color lightGreen = Color(0xFFE0F2F1);
//   static const Color Green = Color(0xFF00E676);
//
//   // ===== TEXT COLORS =====
//   static const Color textPrimary = Color(0xFF0F172A);
//   static const Color textSecondary = Color(0xFF475569);
//   static const Color textTertiary = Color(0xFF94A3B8);
//
//   // ===== STATUS COLORS =====
//   static const Color verified = Color(0xFF00E676);
//   static const Color pending = Color(0xFFF59E0B);
//   static const Color error = Color(0xFFEF4444);
//   static const Color success = Color(0xFF00E676);
//
//   // ===== UI ELEMENT COLORS =====
//   static const Color divider = Color(0xFFE5E7EB);
//   static const Color border = Color(0xFF128C7E);
//
//   static const Color shadow = Color(0x14000000);
//
//   // ===== ICON COLORS =====
//   static const Color iconGray = Color(0xFF64748B);
//   static const Color iconActive = Color(0xFF128C7E);
//
//   // ===== ROLE PORTFOLIO COLORS =====
//   static const Color productDesignerBg = Color(0xFFF0FDFA);
//   static const Color frontendDevBg = Color(0xFFF8FAFC);
//
//   // ===== MISSING DESIGN HELPERS COLORS =====
//   static Color glassBackground = Colors.white.withOpacity(0.1);
//   static Color glassBorder = Colors.white.withOpacity(0.2);
//
//   static const Color neumorphicBase = Color(0xFFE0E5EC);
//   static const Color neumorphicShadowLight = Colors.white;
//   static const Color neumorphicShadowDark = Color(0xFFA3B1C6);
//
//   static const List<Color> holoGradient = [
//     Color(0xFFD602E6), // Purple
//     Color(0xFF00E676), // Green
//     Color(0xFF00D9FF), // Cyan
//   ];
//
//   // ===== GEN Z VIBRANT GRADIENTS =====
//   static const List<Color> sunsetGradient = [
//     Color(0xFFFF6B6B), // Coral
//     Color(0xFFFFE66D), // Yellow
//     Color(0xFFFF6BCB), // Pink
//   ];
//
//   static const List<Color> oceanGradient = [
//     Color(0xFF4FACFE), // Light Blue
//     Color(0xFF00F2FE), // Cyan
//     Color(0xFF43E97B), // Green
//   ];
//
//   static const List<Color> purpleHazeGradient = [
//     Color(0xFF9D50BB), // Purple
//     Color(0xFF6E48AA), // Deep Purple
//     Color(0xFF4A00E0), // Violet
//   ];
//
//   static const List<Color> neonGradient = [
//     Color(0xFF00F5A0), // Neon Green
//     Color(0xFF00D9F5), // Neon Cyan
//   ];
//
//   static const List<Color> fireGradient = [
//     Color(0xFFFF0080), // Hot Pink
//     Color(0xFFFF8C00), // Orange
//     Color(0xFFFFD700), // Gold
//   ];
//
//   // ===== MESH GRADIENTS (Multi-point) =====
//   static const List<Color> meshGradient1 = [
//     Color(0xFF667EEA), // Purple Blue
//     Color(0xFF764BA2), // Purple
//     Color(0xFFF093FB), // Light Purple
//     Color(0xFF4FACFE), // Blue
//   ];
//
//   static const List<Color> meshGradient2 = [
//     Color(0xFFFA709A), // Pink
//     Color(0xFFFEE140), // Yellow
//     Color(0xFF30CFD0), // Cyan
//     Color(0xFF330867), // Deep Purple
//   ];
//
//   // ===== GLASSMORPHISM ENHANCED =====
//   static Color glassWhite = Colors.white.withOpacity(0.1);
//   static Color glassBlack = Colors.black.withOpacity(0.1);
//   static Color glassTint = const Color(0xFF128C7E).withOpacity(0.1);
//
//   // Frosted glass backgrounds
//   static Color frostedLight = Colors.white.withOpacity(0.7);
//   static Color frostedDark = Colors.black.withOpacity(0.3);
//
//   // Glass borders
//   static Color glassBorderLight = Colors.white.withOpacity(0.3);
//   static Color glassBorderDark = Colors.white.withOpacity(0.1);
//
//   // ===== ANIMATED GRADIENT COLORS =====
//   static const List<Color> animatedGradient1 = [
//     Color(0xFF128C7E),
//     Color(0xFF16A191),
//     Color(0xFF00E676),
//   ];
//
//   static const List<Color> animatedGradient2 = [
//     Color(0xFF00E676),
//     Color(0xFF00D9FF),
//     Color(0xFF128C7E),
//   ];
//
//   // ===== CARD GRADIENT OVERLAYS =====
//   static List<Color> cardGradientOverlay = [
//     const Color(0xFF128C7E).withOpacity(0.05),
//     const Color(0xFF00E676).withOpacity(0.1),
//   ];
//
//   static List<Color> cardGradientOverlayDark = [
//     const Color(0xFF16A191).withOpacity(0.1),
//     const Color(0xFF00E676).withOpacity(0.15),
//   ];
// }
