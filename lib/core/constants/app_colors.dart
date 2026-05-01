import 'package:flutter/material.dart';

/// Central color palette for HostelEase.
/// Uses Material Design 3 conventions with a professional blue/white theme.
class AppColors {
  AppColors._();

  // ─── Primary Brand Colors ─────────────────────────────────
  static const Color primary = Color(0xFF1565C0);       // Deep Blue
  static const Color primaryLight = Color(0xFF1E88E5);  // Medium Blue
  static const Color primaryDark = Color(0xFF0D47A1);   // Dark Blue
  static const Color primaryContainer = Color(0xFFD1E4FF);

  // ─── Secondary / Accent ───────────────────────────────────
  static const Color secondary = Color(0xFF0288D1);     // Sky Blue
  static const Color secondaryLight = Color(0xFF4FC3F7);
  static const Color secondaryContainer = Color(0xFFCDE5FF);

  // ─── Tertiary ─────────────────────────────────────────────
  static const Color tertiary = Color(0xFF1B6CA8);
  static const Color tertiaryContainer = Color(0xFFCCE5FF);

  // ─── Semantic Colors ──────────────────────────────────────
  static const Color success = Color(0xFF2E7D32);
  static const Color successLight = Color(0xFF4CAF50);
  static const Color successContainer = Color(0xFFD7F5D8);

  static const Color warning = Color(0xFFF57F17);
  static const Color warningLight = Color(0xFFFFCA28);
  static const Color warningContainer = Color(0xFFFFF3CD);

  static const Color error = Color(0xFFC62828);
  static const Color errorLight = Color(0xFFEF5350);
  static const Color errorContainer = Color(0xFFFFDAD6);

  static const Color info = Color(0xFF0277BD);
  static const Color infoContainer = Color(0xFFD1ECF1);

  // ─── Neutral / Surface Colors ─────────────────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF4F6F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFEEF2F8);
  static const Color outline = Color(0xFFBDBDBD);
  static const Color outlineVariant = Color(0xFFE0E0E0);
  static const Color divider = Color(0xFFE8ECF0);

  // ─── Text Colors ─────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF616161);
  static const Color textTertiary = Color(0xFF9E9E9E);
  static const Color textDisabled = Color(0xFFBDBDBD);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ─── Room Status Colors ──────────────────────────────────
  static const Color roomVacant = Color(0xFF4CAF50);       // Green
  static const Color roomOccupied = Color(0xFFE53935);     // Red
  static const Color roomMaintenance = Color(0xFFFF9800);  // Orange/Yellow

  // ─── Dark Theme Colors ───────────────────────────────────
  static const Color darkBackground = Color(0xFF0F1923);
  static const Color darkSurface = Color(0xFF1A2535);
  static const Color darkSurfaceVariant = Color(0xFF243448);
  static const Color darkPrimary = Color(0xFF90CAF9);
  static const Color darkTextPrimary = Color(0xFFE8EDF5);
  static const Color darkTextSecondary = Color(0xFFB0BEC5);
  static const Color darkDivider = Color(0xFF2D3E50);
  static const Color darkOutline = Color(0xFF37474F);

  // ─── Gradient Definitions ────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primaryLight],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1565C0), Color(0xFF1E88E5)],
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFE3F2FD), Color(0xFFF4F6F9)],
  );

  // ─── Shadow ───────────────────────────────────────────────
  static const Color shadowColor = Color(0x1A1565C0);

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: shadowColor,
      blurRadius: 12,
      offset: const Offset(0, 4),
      spreadRadius: 0,
    ),
  ];

  static List<BoxShadow> buttonShadow = [
    BoxShadow(
      color: primary.withOpacity(0.3),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];
}
