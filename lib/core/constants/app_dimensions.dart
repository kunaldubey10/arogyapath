/// App-wide dimension constants for consistent spacing, sizing, and layout.
/// Follows 4dp grid system for alignment and visual rhythm.
class AppDimensions {
  AppDimensions._();

  // ── SPACING (4dp grid) ────────────────────────────────────────
  static const double spaceXXS = 2.0;
  static const double spaceXS = 4.0;
  static const double spaceSM = 8.0;
  static const double spaceMD = 12.0;
  static const double spaceLG = 16.0;
  static const double spaceXL = 20.0;
  static const double spaceXXL = 24.0;
  static const double space3XL = 32.0;
  static const double space4XL = 40.0;
  static const double space5XL = 48.0;
  static const double space6XL = 64.0;

  // ── BORDER RADIUS ─────────────────────────────────────────────
  static const double radiusXS = 4.0;
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusXXL = 24.0;
  static const double radiusFull = 100.0; // pill/circular

  // ── ICON SIZES ────────────────────────────────────────────────
  static const double iconXS = 14.0;
  static const double iconSM = 18.0;
  static const double iconMD = 22.0;
  static const double iconLG = 26.0;
  static const double iconXL = 32.0;
  static const double iconXXL = 40.0;
  static const double iconHero = 56.0;

  // ── COMPONENT SIZES ───────────────────────────────────────────
  static const double buttonHeightSM = 40.0;
  static const double buttonHeightMD = 48.0;
  static const double buttonHeightLG = 56.0;
  static const double inputHeight = 56.0;
  static const double bottomNavHeight = 68.0;
  static const double appBarHeight = 60.0;
  static const double avatarSM = 36.0;
  static const double avatarMD = 48.0;
  static const double avatarLG = 64.0;
  static const double avatarXL = 88.0;

  // ── CARD DIMENSIONS ───────────────────────────────────────────
  static const double cardElevationLow = 2.0;
  static const double cardElevationMed = 6.0;
  static const double cardElevationHigh = 12.0;
  static const double cardMinHeight = 80.0;

  // ── HORIZONTAL PADDING ────────────────────────────────────────
  static const double screenPaddingH = 20.0;
  static const double screenPaddingV = 16.0;

  // ── ONBOARDING ────────────────────────────────────────────────
  static const double onboardingImageHeight = 280.0;

  // ── FAB ───────────────────────────────────────────────────────
  static const double fabSize = 56.0;

  // ── SHADOW ────────────────────────────────────────────────────
  static const double shadowBlurSM = 8.0;
  static const double shadowBlurMD = 16.0;
  static const double shadowBlurLG = 24.0;

  // ── ANIMATION DURATIONS ───────────────────────────────────────
  static const int durationFast = 150;      // ms
  static const int durationNormal = 250;    // ms
  static const int durationSlow = 400;      // ms
  static const int durationVerySlow = 600;  // ms
}
