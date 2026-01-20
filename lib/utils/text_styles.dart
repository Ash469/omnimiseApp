import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

class AppTextStyles {
  // ===== HEADERS =====
  static final TextStyle h1 = GoogleFonts.splineSans(
    fontSize: 26,
    fontWeight: FontWeight.w700, // Bold
    color: AppColors.textPrimary,
  );

  static final TextStyle h2 = GoogleFonts.splineSans(
    fontSize: 22,
    fontWeight: FontWeight.w600, // Semi-bold
    color: AppColors.textPrimary,
  );

  static final TextStyle headers = GoogleFonts.splineSans(
      fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black);

  static final TextStyle h3 = GoogleFonts.splineSans(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  // ===== BODY TEXT =====
  static final TextStyle bodyLarge = GoogleFonts.splineSans(
    fontSize: 16,
    fontWeight: FontWeight.w400, // Regular
    color: AppColors.textPrimary,
  );

  static final TextStyle bodyMedium = GoogleFonts.splineSans(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  static final TextStyle bodySmall = GoogleFonts.splineSans(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  // ===== CAPTION & LABEL =====
  static final TextStyle caption = GoogleFonts.splineSans(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: AppColors.textTertiary,
  );

  static final TextStyle label = GoogleFonts.splineSans(
    fontSize: 12,
    fontWeight: FontWeight.w500, // Medium
    color: AppColors.textSecondary,
    letterSpacing: 0.4,
  );

  // ===== BUTTON =====
  static final TextStyle button = GoogleFonts.splineSans(
    fontSize: 14,
    fontWeight: FontWeight.w600, // Semi-bold
    color: Colors.white,
  );

  // ===== LINK =====
  static final TextStyle link = GoogleFonts.splineSans(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.primary,
    decoration: TextDecoration.underline,
  );
}
