import 'package:flutter/material.dart';

class AppTokens {
  AppTokens._();

  static const Color royalBlue = Color(0xFF17469E);
  static const Color corporateBlue = Color(0xFF0B5CC5);
  static const Color orange = Color(0xFFFF7900);
  static const Color background = Color(0xFFF4F7FC);
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color border = Color(0xFFDCE4F0);
  static const Color lightTint = Color(0xFFEDF3FB);
  static const Color inputFill = Color(0xFFF8FAFD);
  static const Color text = Color(0xFF17233F);
  static const Color mutedText = Color(0xFF64748B);
  static const Color hintText = Color(0xFF94A3B8);
  static const Color success = Color(0xFF198754);
  static const Color error = Color(0xFFDC3545);
  static const Color warning = Color(0xFFF59E0B);
  static const Color disabledFill = Color(0xFFD5DCEB);
  static const Color darkBackground = Color(0xFF111827);
  static const Color darkSurface = Color(0xFF1F2937);
  static const Color darkBorder = Color(0xFF374151);

  static const double space4 = 4;
  static const double space6 = 6;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double fieldLabelGap = 6;
  static const double font12 = 12;
  static const double font13 = 13;
  static const double font14 = 14;
  static const double font15 = 15;
  static const double font18 = 18;
  static const double font22 = 22;
  static const double font28 = 28;
  static const double titleLetterSpacing = 2;
  static const double badgeLetterSpacing = 0.3;

  static const double radius10 = 10;
  static const double radius12 = 12;
  static const double radius16 = 16;
  static const double radiusFull = 9999;

  static const double primaryButtonHeight = 48;
  static const double labeledPrimaryButtonWidth = 184;
  static const double fullWidthButtonHeight = 52;
  static const double compactButtonHeight = 36;
  static const double iconButtonSize = 40;
  static const double compactIconButtonSize = 36;
  static const double fieldHeight = 48;
  static const double cardPadding = 18;
  static const double infoCardMinHeight = 112;
  static const double desktopPagePadding = 20;
  static const double timetableMinWidth = 910;
  static const double timetableMaxWidth = 1000;
  static const double timetableTimeColumnWidth = 100;
  static const double timetableHeaderHeight = 34;
  static const double timetableRowHeight = 56;
  static const double timetableBreakHeight = 30;
  static const double tableBorderWidth = 0.5;

  static const BoxShadow shadowLight = BoxShadow(
    color: Color(0x0D000000),
    blurRadius: 2,
    offset: Offset(0, 1),
  );
  static const BoxShadow shadowMedium = BoxShadow(
    color: Color(0x19000000),
    blurRadius: 8,
    offset: Offset(0, 4),
  );
  static const BoxShadow shadowLarge = BoxShadow(
    color: Color(0x26000000),
    blurRadius: 16,
    offset: Offset(0, 10),
  );

  static const LinearGradient breakStripeGradient = LinearGradient(
    colors: [
      Color(0x26FF6C02),
      Color(0xFFFFFFFF),
      Color(0x26FF6C02),
      Color(0xFFFFFFFF),
      Color(0x26FF6C02),
    ],
    stops: [0, 0.25, 0.5, 0.75, 1],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
