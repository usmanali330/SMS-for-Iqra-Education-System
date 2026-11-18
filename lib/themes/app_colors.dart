import 'package:flutter/material.dart';
import 'app_tokens.dart';

/// Backward-compatible names mapped to the shared UI palette.
class AppColors {
  static const Color primary = AppTokens.royalBlue;
  static const Color primaryDark = AppTokens.royalBlue;
  static const Color primaryLight = AppTokens.lightTint;
  static const Color primaryMuted = AppTokens.border;
  static const Color secondary = AppTokens.corporateBlue;
  static const Color secondaryDark = AppTokens.royalBlue;
  static const Color secondaryLight = AppTokens.lightTint;
  static const Color tertiary = AppTokens.royalBlue;
  static const Color tertiaryLight = AppTokens.inputFill;

  static const Color accentTeal = AppTokens.corporateBlue;
  static const Color accentTealLight = AppTokens.lightTint;
  static const Color accentRose = AppTokens.error;
  static const Color accentRoseLight = AppTokens.lightTint;
  static const Color accentGold = AppTokens.warning;
  static const Color accentGoldLight = AppTokens.lightTint;
  static const Color accentViolet = AppTokens.royalBlue;
  static const Color accentVioletLight = AppTokens.lightTint;
  static const Color accentEmerald = AppTokens.success;
  static const Color accentEmeraldLight = AppTokens.lightTint;
  static const Color accentSky = AppTokens.corporateBlue;
  static const Color accentSkyLight = AppTokens.lightTint;
  static const Color accentPink = AppTokens.error;
  static const Color accentPinkLight = AppTokens.lightTint;

  static const Color success = AppTokens.success;
  static const Color successDark = AppTokens.success;
  static const Color successLight = AppTokens.lightTint;
  static const Color warning = AppTokens.warning;
  static const Color warningDark = AppTokens.warning;
  static const Color warningLight = AppTokens.lightTint;
  static const Color error = AppTokens.error;
  static const Color errorDark = AppTokens.error;
  static const Color errorLight = AppTokens.lightTint;
  static const Color info = AppTokens.corporateBlue;
  static const Color infoDark = AppTokens.royalBlue;
  static const Color infoLight = AppTokens.lightTint;

  static const Color white = AppTokens.white;
  static const Color black = Color(0xFF000000);
  static const Color background = AppTokens.background;
  static const Color backgroundDark = AppTokens.darkBackground;
  static const Color surface = AppTokens.white;
  static const Color surfaceDark = AppTokens.darkSurface;
  static const Color border = AppTokens.border;
  static const Color borderDark = AppTokens.darkBorder;
  static const Color borderLight = AppTokens.lightTint;
  static const Color textPrimary = AppTokens.text;
  static const Color textSecondary = AppTokens.mutedText;
  static const Color textMuted = AppTokens.hintText;
  static const Color textDisabled = AppTokens.disabledFill;
  static const Color textPrimaryDark = AppTokens.white;
  static const Color textSecondaryDark = AppTokens.border;

  static const Color gray50 = AppTokens.inputFill;
  static const Color gray100 = AppTokens.lightTint;
  static const Color gray200 = AppTokens.border;
  static const Color gray300 = AppTokens.disabledFill;
  static const Color gray400 = AppTokens.hintText;
  static const Color gray500 = AppTokens.mutedText;
  static const Color gray600 = AppTokens.mutedText;
  static const Color gray700 = AppTokens.text;
  static const Color gray800 = AppTokens.text;
  static const Color gray900 = AppTokens.text;

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [AppTokens.royalBlue, AppTokens.corporateBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient successGradient = LinearGradient(
    colors: [AppTokens.success, AppTokens.success],
  );
  static const LinearGradient warningGradient = LinearGradient(
    colors: [AppTokens.warning, AppTokens.warning],
  );
  static const LinearGradient dangerGradient = LinearGradient(
    colors: [AppTokens.error, AppTokens.error],
  );
  static const LinearGradient infoGradient = LinearGradient(
    colors: [AppTokens.corporateBlue, AppTokens.royalBlue],
  );
  static const LinearGradient violetGradient = LinearGradient(
    colors: [AppTokens.royalBlue, AppTokens.corporateBlue],
  );
  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [AppTokens.white, AppTokens.background],
  );

  static List<BoxShadow> get shadowSm => [
    BoxShadow(color: black.withValues(alpha: 0.04), blurRadius: 4, offset: const Offset(0, 1)),
  ];
  static List<BoxShadow> get shadowMd => [
    BoxShadow(color: black.withValues(alpha: 0.07), blurRadius: 12, offset: const Offset(0, 4)),
  ];
  static List<BoxShadow> get shadowLg => [
    BoxShadow(color: black.withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, 8)),
  ];
  static List<BoxShadow> get shadowXl => shadowLg;
  static List<BoxShadow> get shadowPrimary => [
    BoxShadow(color: corporateBlue.withValues(alpha: 0.12), blurRadius: 12, offset: const Offset(0, 4)),
  ];
  static List<BoxShadow> get shadowHover => shadowMd;

  static const Color corporateBlue = AppTokens.corporateBlue;

  static Color withAlpha(Color color, double alpha) => color.withValues(alpha: alpha);
  static Color getLightVariant(Color color) => color.withValues(alpha: 0.1);

  static Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
      case 'paid':
      case 'present':
      case 'passed':
        return success;
      case 'pending':
      case 'partial':
        return warning;
      case 'inactive':
      case 'unpaid':
      case 'absent':
      case 'failed':
      case 'overdue':
        return error;
      default:
        return info;
    }
  }

  static LinearGradient getPortalGradient(String portal) => primaryGradient;
}
