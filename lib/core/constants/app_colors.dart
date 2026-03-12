import 'package:flutter/material.dart';

/// ArogyaPath Brand Color System
/// Premium 3-color palette: Deep Teal + Warm Saffron + Pure White
/// Inspired by India's natural landscape and healthcare trust
class AppColors {
  AppColors._();

  // ── PRIMARY: Deep Medical Teal ─────────────────────────────────
  static const Color primary = Color(0xFF0A7EA4);       // Main brand
  static const Color primaryDark = Color(0xFF055F7F);    // Darker variant
  static const Color primaryLight = Color(0xFF4AAFC8);  // Lighter variant
  static const Color primarySurface = Color(0xFFE8F5FA); // Background tint

  // ── SECONDARY: Warm Saffron (India's health & vitality) ────────
  static const Color accent = Color(0xFFFF8C42);         // Warm action
  static const Color accentDark = Color(0xFFD96E20);     // Pressed state
  static const Color accentLight = Color(0xFFFFB380);    // Soft accent
  static const Color accentSurface = Color(0xFFFFF3EA);  // BG tint

  // ── TERTIARY: Trust Green (Health & life) ─────────────────────
  static const Color success = Color(0xFF2EB872);        // Positive
  static const Color successDark = Color(0xFF1A9057);
  static const Color successLight = Color(0xFF96DFB2);   // Light success tint
  static const Color successSurface = Color(0xFFE8F8F1);

  // ── NEUTRALS ──────────────────────────────────────────────────
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF7FAFB);    // App background
  static const Color surface = Color(0xFFFFFFFF);        // Card surface
  static const Color surfaceVariant = Color(0xFFF2F6F8); // Alt surface

  // ── TEXT ──────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF1A2332);    // Headlines
  static const Color textSecondary = Color(0xFF5A6A7A);  // Body text
  static const Color textTertiary = Color(0xFF8FA3B0);   // Hints/captions
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnAccent = Color(0xFFFFFFFF);

  // ── SEMANTIC ──────────────────────────────────────────────────
  static const Color error = Color(0xFFE63946);
  static const Color errorLight = Color(0xFFF4A0A5);     // Light error tint
  static const Color errorSurface = Color(0xFFFDE8EA);
  static const Color warning = Color(0xFFF4A11B);
  static const Color warningSurface = Color(0xFFFEF3E2);
  static const Color info = Color(0xFF3A86FF);
  static const Color infoLight = Color(0xFFC8D8FF);      // Light info tint
  static const Color infoSurface = Color(0xFFECF3FF);

  // ── DIVIDERS & BORDERS ────────────────────────────────────────
  static const Color divider = Color(0xFFE5EDF2);
  static const Color border = Color(0xFFD0DDE5);
  static const Color borderFocus = Color(0xFF0A7EA4);

  // ── SHADOWS ───────────────────────────────────────────────────
  static const Color shadowLight = Color(0x1A0A7EA4);
  static const Color shadowMedium = Color(0x260A7EA4);
  static const Color shadowColor = shadowMedium;         // Convenience alias

  // ── GRADIENT PRESETS ──────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, primary, primaryLight],
  );

  static const LinearGradient primaryHeroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF055F7F), Color(0xFF0A7EA4)],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentDark, accent],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFFFFF), Color(0xFFF7FAFB)],
  );

  // ── SPECIALTY COLORS (feature-specific) ───────────────────────
  static const Color doctorTag = Color(0xFF6C63FF);    // Consultation
  static const Color medicineTag = Color(0xFF2EB872);  // Medicine
  static const Color recordTag = Color(0xFF0A7EA4);    // Health records
  static const Color emergencyTag = Color(0xFFE63946); // Emergency
  static const Color appointmentTag = Color(0xFFFF8C42); // Appointment
}
