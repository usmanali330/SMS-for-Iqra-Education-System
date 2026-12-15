import 'package:flutter/material.dart';
import '../themes/app_tokens.dart';
import '../services/settings_service.dart';
export 'overflow_fix.dart'; // Export overflow prevention utilities

class AppConstants {
  // App Info
  static const String appName = 'School Management System';
  static const String appVersion = '1.0.0';

  // API Configuration
  static const String baseUrl = 'https://api.example.com/v1';
  static const Duration apiTimeoutDuration = Duration(seconds: 30);

  // Navigation targets
  static const List<String> notificationTargets = [
    'All',
    'Students',
    'Teachers',
    'Parents',
    'Staff',
  ];

  // Date/Time formats
  static const String dateFormatPattern = 'dd/MM/yyyy';
  static const String dateTimeFormatPattern = 'dd/MM/yyyy HH:mm';
  static const String timeFormatPattern = 'HH:mm';

  // Pagination
  static const int pageSize = 20;

  // Animation durations
  static const Duration fastAnimationDuration = Duration(milliseconds: 200);
  static const Duration normalAnimationDuration = Duration(milliseconds: 300);
  static const Duration slowAnimationDuration = Duration(milliseconds: 500);
}

class AppSpacing {
  static const double xs = AppTokens.space4;
  static const double sm = AppTokens.space8;
  static const double md = AppTokens.space12;
  static const double lg = AppTokens.space16;
  static const double xl = AppTokens.space24;
  static const double xxl = AppTokens.space32;
  static const double xxxl = AppTokens.space32;
}

class AppRadius {
  static const double xs = AppTokens.radius10;
  static const double sm = AppTokens.radius10;
  static const double md = AppTokens.radius12;
  static const double lg = AppTokens.radius16;
  static const double xl = AppTokens.radius16;
  static const double full = AppTokens.radiusFull;
}

class AppShadows {
  static const BoxShadow light = AppTokens.shadowLight;
  static const BoxShadow medium = AppTokens.shadowMedium;
  static const BoxShadow large = AppTokens.shadowLarge;
}

// Responsive size helper
class ResponsiveSize {
  // Breakpoints
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 1024;
  static const double desktopBreakpoint = 1200;
  static const double largeDesktopBreakpoint = 1600;

  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < mobileBreakpoint;
  }

  static bool isSmallMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 400;
  }

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= mobileBreakpoint && width < tabletBreakpoint;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= tabletBreakpoint;
  }

  static bool isLargeDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= largeDesktopBreakpoint;
  }

  // Get current screen category
  static String getScreenCategory(BuildContext context) {
    if (isSmallMobile(context)) return 'small_mobile';
    if (isMobile(context)) return 'mobile';
    if (isTablet(context)) return 'tablet';
    if (isLargeDesktop(context)) return 'large_desktop';
    return 'desktop';
  }

  static double getResponsivePadding(BuildContext context) {
    if (isLargeDesktop(context)) return AppSpacing.xxl;
    if (isDesktop(context)) return AppSpacing.xl;
    if (isTablet(context)) return AppSpacing.lg;
    return AppSpacing.md;
  }

  static double getResponsiveFontSize(BuildContext context, double baseSize) {
    if (isLargeDesktop(context)) return baseSize * 1.15;
    if (isDesktop(context)) return baseSize * 1.05;
    if (isTablet(context)) return baseSize;
    if (isSmallMobile(context)) return baseSize * 0.85;
    return baseSize * 0.9;
  }

  // Get responsive grid cross axis count
  static int getGridCrossAxisCount(
    BuildContext context, {
    int mobile = 2,
    int tablet = 3,
    int desktop = 4,
    int largeDesktop = 5,
  }) {
    if (isLargeDesktop(context)) return largeDesktop;
    if (isDesktop(context)) return desktop;
    if (isTablet(context)) return tablet;
    return mobile;
  }

  // Get responsive childAspectRatio for GridView
  static double getGridChildAspectRatio(
    BuildContext context, {
    double mobile = 1.0,
    double tablet = 1.2,
    double desktop = 1.4,
  }) {
    if (isDesktop(context)) return desktop;
    if (isTablet(context)) return tablet;
    return mobile;
  }

  // Get screen width
  static double getWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  // Get screen height
  static double getHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  // Get responsive width percentage
  static double getWidthPercentage(BuildContext context, double percentage) {
    return getWidth(context) * (percentage / 100);
  }

  // Get adaptive spacing
  static double getAdaptiveSpacing(
    BuildContext context, {
    double mobile = AppSpacing.md,
    double tablet = AppSpacing.lg,
    double desktop = AppSpacing.xl,
  }) {
    if (isDesktop(context)) return desktop;
    if (isTablet(context)) return tablet;
    return mobile;
  }
}

// Date/Time helpers
class DateTimeHelper {
  static String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  static String formatDateTime(DateTime dateTime) {
    return '${formatDate(dateTime)} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  static String formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  static String getRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inSeconds < 60) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return formatDate(dateTime);
    }
  }
}

// String extensions
extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1);
  }

  bool isValidEmail() {
    return RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    ).hasMatch(this);
  }

  bool isValidPhone() {
    return RegExp(r'^\d{10,}$').hasMatch(replaceAll(RegExp(r'[^\d]'), ''));
  }

  bool isNull() {
    return isEmpty;
  }
}

// Number extensions
extension DoubleExtension on double {
  String toFormattedString({int decimalPlaces = 2}) {
    return toStringAsFixed(decimalPlaces);
  }

  String toCurrency() {
    return SettingsService().formatCurrency(this);
  }
}
