import 'package:flutter/material.dart';

/// Centralized Color System for Enterprise School ERP
/// Ensures consistent theming across all portals and modules
class AppColors {
  // ═══════════════════════════════════════
  // PRIMARY BRAND COLORS
  // ═══════════════════════════════════════
  
  /// Main primary color - Royal Blue
  static const Color primary = Color(0xFF2563EB);
  static const Color primaryDark = Color(0xFF1E40AF);
  static const Color primaryLight = Color(0xFFEFF6FF);
  static const Color primaryMuted = Color(0xFFDBEAFE);
  
  /// Secondary color - Indigo
  static const Color secondary = Color(0xFF4F46E5);
  static const Color secondaryDark = Color(0xFF3730A3);
  static const Color secondaryLight = Color(0xFFEEF2FF);
  
  /// Tertiary color - Slate
  static const Color tertiary = Color(0xFF1E293B);
  static const Color tertiaryLight = Color(0xFFF8FAFC);
  
  // ═══════════════════════════════════════
  // ACCENT COLORS
  // ═══════════════════════════════════════
  
  static const Color accentTeal = Color(0xFF0D9488);
  static const Color accentTealLight = Color(0xFFCCFBF1);
  
  static const Color accentRose = Color(0xFFE11D48);
  static const Color accentRoseLight = Color(0xFFFFE4E6);
  
  static const Color accentGold = Color(0xFFD97706);
  static const Color accentGoldLight = Color(0xFFFEF3C7);
  
  static const Color accentViolet = Color(0xFF7C3AED);
  static const Color accentVioletLight = Color(0xFFEDE9FE);
  
  static const Color accentEmerald = Color(0xFF10B981);
  static const Color accentEmeraldLight = Color(0xFFD1FAE5);
  
  static const Color accentSky = Color(0xFF0EA5E9);
  static const Color accentSkyLight = Color(0xFFE0F2FE);
  
  static const Color accentPink = Color(0xFFEC4899);
  static const Color accentPinkLight = Color(0xFFFCE7F3);
  
  // ═══════════════════════════════════════
  // STATUS COLORS (Semantic)
  // ═══════════════════════════════════════
  
  /// Success - Green
  static const Color success = Color(0xFF10B981);
  static const Color successDark = Color(0xFF059669);
  static const Color successLight = Color(0xFFD1FAE5);
  
  /// Warning - Amber
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningDark = Color(0xFFD97706);
  static const Color warningLight = Color(0xFFFEF3C7);
  
  /// Error/Danger - Red
  static const Color error = Color(0xFFEF4444);
  static const Color errorDark = Color(0xFFDC2626);
  static const Color errorLight = Color(0xFFFEE2E2);
  
  /// Info - Blue
  static const Color info = Color(0xFF3B82F6);
  static const Color infoDark = Color(0xFF2563EB);
  static const Color infoLight = Color(0xFFDBEAFE);
  
  // ═══════════════════════════════════════
  // NEUTRAL COLORS (Slate Palette)
  // ═══════════════════════════════════════
  
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  
  // Background colors
  static const Color background = Color(0xFFF8FAFC);
  static const Color backgroundDark = Color(0xFF0F172A);
  
  // Surface colors
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E293B);
  
  // Border colors
  static const Color border = Color(0xFFE2E8F0);
  static const Color borderDark = Color(0xFF334155);
  static const Color borderLight = Color(0xFFF1F5F9);
  
  // Text colors
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textDisabled = Color(0xFFCBD5E1);
  
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  
  // Gray scale
  static const Color gray50 = Color(0xFFF8FAFC);
  static const Color gray100 = Color(0xFFF1F5F9);
  static const Color gray200 = Color(0xFFE2E8F0);
  static const Color gray300 = Color(0xFFCBD5E1);
  static const Color gray400 = Color(0xFF94A3B8);
  static const Color gray500 = Color(0xFF64748B);
  static const Color gray600 = Color(0xFF475569);
  static const Color gray700 = Color(0xFF334155);
  static const Color gray800 = Color(0xFF1E293B);
  static const Color gray900 = Color(0xFF0F172A);
  
  // ═══════════════════════════════════════
  // GRADIENTS
  // ═══════════════════════════════════════
  
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient successGradient = LinearGradient(
    colors: [accentEmerald, Color(0xFF38F9D7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient warningGradient = LinearGradient(
    colors: [accentGold, warning],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient dangerGradient = LinearGradient(
    colors: [accentPink, accentRose],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient infoGradient = LinearGradient(
    colors: [accentSky, primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient violetGradient = LinearGradient(
    colors: [accentViolet, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [white, background],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Portal-specific gradients
  static const LinearGradient adminGradient = LinearGradient(
    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient teacherGradient = LinearGradient(
    colors: [accentPink, accentRose],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient studentGradient = LinearGradient(
    colors: [accentSky, Color(0xFF00F2FE)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient parentGradient = LinearGradient(
    colors: [accentEmerald, Color(0xFF38F9D7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // ═══════════════════════════════════════
  // SHADOWS
  // ═══════════════════════════════════════
  
  static List<BoxShadow> get shadowSm => [
    BoxShadow(
      color: black.withValues(alpha: 0.05),
      blurRadius: 4,
      offset: const Offset(0, 1),
    ),
  ];
  
  static List<BoxShadow> get shadowMd => [
    BoxShadow(
      color: black.withValues(alpha: 0.08),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];
  
  static List<BoxShadow> get shadowLg => [
    BoxShadow(
      color: black.withValues(alpha: 0.1),
      blurRadius: 20,
      offset: const Offset(0, 10),
    ),
  ];
  
  static List<BoxShadow> get shadowXl => [
    BoxShadow(
      color: black.withValues(alpha: 0.12),
      blurRadius: 30,
      offset: const Offset(0, 15),
    ),
  ];
  
  static List<BoxShadow> get shadowPrimary => [
    BoxShadow(
      color: primary.withValues(alpha: 0.2),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];
  
  static List<BoxShadow> get shadowHover => [
    BoxShadow(
      color: primary.withValues(alpha: 0.15),
      blurRadius: 24,
      offset: const Offset(0, 12),
    ),
  ];
  
  // ═══════════════════════════════════════
  // HELPER METHODS
  // ═══════════════════════════════════════
  
  /// Get color with alpha value
  static Color withAlpha(Color color, double alpha) {
    return color.withValues(alpha: alpha);
  }
  
  /// Get lighter variant of color
  static Color getLightVariant(Color color) {
    return color.withValues(alpha: 0.1);
  }
  
  /// Get status color based on string value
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
  
  /// Get gradient for portal type
  static LinearGradient getPortalGradient(String portal) {
    switch (portal.toLowerCase()) {
      case 'admin':
        return adminGradient;
      case 'teacher':
        return teacherGradient;
      case 'student':
        return studentGradient;
      case 'parent':
        return parentGradient;
      default:
        return primaryGradient;
    }
  }
}
