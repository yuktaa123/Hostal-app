import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

/// Convenience text style shortcuts built on Poppins.
/// Use these directly where the full TextTheme lookup feels verbose.
class AppTextStyles {
  AppTextStyles._();

  // ─── Display ─────────────────────────────────────────────
  static TextStyle displayLarge({Color? color}) => GoogleFonts.poppins(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textPrimary,
        letterSpacing: -0.5,
      );

  static TextStyle displayMedium({Color? color}) => GoogleFonts.poppins(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textPrimary,
        letterSpacing: -0.25,
      );

  // ─── Heading ─────────────────────────────────────────────
  static TextStyle h1({Color? color}) => GoogleFonts.poppins(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle h2({Color? color}) => GoogleFonts.poppins(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle h3({Color? color}) => GoogleFonts.poppins(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textPrimary,
      );

  static TextStyle h4({Color? color}) => GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textPrimary,
      );

  // ─── Body ────────────────────────────────────────────────
  static TextStyle bodyLarge({Color? color}) => GoogleFonts.poppins(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textPrimary,
        height: 1.5,
      );

  static TextStyle bodyMedium({Color? color}) => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textSecondary,
        height: 1.5,
      );

  static TextStyle bodySmall({Color? color}) => GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textTertiary,
        height: 1.4,
      );

  // ─── Label ───────────────────────────────────────────────
  static TextStyle labelLarge({Color? color}) => GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textPrimary,
        letterSpacing: 0.1,
      );

  static TextStyle labelMedium({Color? color}) => GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textSecondary,
        letterSpacing: 0.5,
      );

  static TextStyle labelSmall({Color? color}) => GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: color ?? AppColors.textTertiary,
        letterSpacing: 0.5,
      );

  // ─── Button ──────────────────────────────────────────────
  static TextStyle button({Color? color}) => GoogleFonts.poppins(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.white,
        letterSpacing: 0.5,
      );

  // ─── Caption ─────────────────────────────────────────────
  static TextStyle caption({Color? color}) => GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        color: color ?? AppColors.textTertiary,
        letterSpacing: 0.4,
      );

  // ─── Overline ────────────────────────────────────────────
  static TextStyle overline({Color? color}) => GoogleFonts.poppins(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.textTertiary,
        letterSpacing: 1.5,
      );

  // ─── Stat Card Styles ────────────────────────────────────
  static TextStyle statValue({Color? color}) => GoogleFonts.poppins(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.primary,
        height: 1.2,
      );

  static TextStyle statLabel({Color? color}) => GoogleFonts.poppins(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: color ?? AppColors.textSecondary,
      );

  // ─── Amount / Price ──────────────────────────────────────
  static TextStyle amount({Color? color, double fontSize = 20}) =>
      GoogleFonts.poppins(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        color: color ?? AppColors.primary,
      );

  // ─── Status Badge ────────────────────────────────────────
  static TextStyle badge({Color? color}) => GoogleFonts.poppins(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: color ?? AppColors.white,
        letterSpacing: 0.3,
      );
}
