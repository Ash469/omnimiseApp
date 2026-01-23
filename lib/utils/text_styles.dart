import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class AppTextStyles {
  // ===== HEADERS =====
  static final TextStyle h1 = GoogleFonts.merriweather(
    fontSize: 26,
    fontWeight: FontWeight.w700, // Bold
    color: AppColors.textPrimary,
  );

  static final TextStyle h2 = GoogleFonts.merriweather(
    fontSize: 22,
    fontWeight: FontWeight.w600, // Semi-bold
    color: AppColors.textPrimary,
  );

  static final TextStyle headers = GoogleFonts.merriweather(
      fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black);

  static final TextStyle h3 = GoogleFonts.merriweather(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // ===== BODY TEXT =====
  static final TextStyle bodyLarge = GoogleFonts.merriweather(
    fontSize: 16,
    fontWeight: FontWeight.w400, // Regular
    color: AppColors.textPrimary,
  );

  static final TextStyle bodyMedium = GoogleFonts.merriweather(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  static final TextStyle bodySmall = GoogleFonts.merriweather(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  // ===== CAPTION & LABEL =====
  static final TextStyle caption = GoogleFonts.merriweather(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: AppColors.textTertiary,
  );

  static final TextStyle label = GoogleFonts.merriweather(
    fontSize: 12,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textSecondary,
    letterSpacing: 0.4,
  );

  // ===== BUTTON =====
  static final TextStyle button = GoogleFonts.merriweather(
    fontSize: 14,
    fontWeight: FontWeight.w600, // Semi-bold
    color: Colors.white,
  );

  // ===== LINK =====
  static final TextStyle link = GoogleFonts.merriweather(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.primary,
    decoration: TextDecoration.underline,
  );
}
