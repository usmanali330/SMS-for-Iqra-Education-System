import 'package:flutter/material.dart';

class AppConstants {
  // App Info
  static const String appName = 'Enterprise School Management';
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
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double xxxl = 48.0;
}

class AppRadius {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 20.0;
  static const double full = 9999.0;
}

class AppShadows {
  static const BoxShadow light = BoxShadow(
    color: Color(0x0D000000),
    blurRadius: 2,
    offset: Offset(0, 1),
  );

  static const BoxShadow medium = BoxShadow(
    color: Color(0x19000000),
    blurRadius: 8,
    offset: Offset(0, 4),
  );

  static const BoxShadow large = BoxShadow(
    color: Color(0x26000000),
    blurRadius: 16,
    offset: Offset(0, 10),
  );
}

// Responsive size helper
class ResponsiveSize {
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }

  static bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.width >= 600 &&
        MediaQuery.of(context).size.width < 1200;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1200;
  }

  static double getResponsivePadding(BuildContext context) {
    if (isDesktop(context)) return AppSpacing.xl;
    if (isTablet(context)) return AppSpacing.lg;
    return AppSpacing.lg;
  }

  static double getResponsiveFontSize(BuildContext context, double baseSize) {
    if (isDesktop(context)) return baseSize * 1.1;
    if (isTablet(context)) return baseSize;
    if (MediaQuery.of(context).size.width < 400) return baseSize * 0.9;
    return baseSize;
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
    return '₹${toStringAsFixed(2)}';
  }
}
