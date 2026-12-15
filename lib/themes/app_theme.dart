import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_tokens.dart';

class AppTheme {
  static TextStyle _offlineFont({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
  }) => TextStyle(
    fontFamily: 'Segoe UI',
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
  );

  static const Color primaryBlue = AppTokens.royalBlue;
  static const Color corporateBlue = AppTokens.corporateBlue;
  static const Color actionOrange = AppTokens.orange;
  static const Color secondaryIndigo = AppTokens.corporateBlue;
  static const Color primaryBlueDark = AppTokens.royalBlue;
  static const Color primaryBlueLight = AppTokens.lightTint;
  static const Color accentTeal = AppTokens.corporateBlue;
  static const Color accentRose = AppTokens.error;
  static const Color accentGold = AppTokens.warning;
  static const Color accentViolet = AppTokens.royalBlue;
  static const Color accentPurple = AppTokens.royalBlue;
  static const Color white = AppTokens.white;
  static const Color background = AppTokens.background;
  static const Color surface = AppTokens.white;
  static const Color border = AppTokens.border;
  static const Color textDark = AppTokens.text;
  static const Color textSecondary = AppTokens.mutedText;
  static const Color textMuted = AppTokens.hintText;
  static const Color secondaryGray = AppTokens.mutedText;
  static const Color mediumGray = AppTokens.hintText;
  static const Color secondaryGrayLight = AppTokens.lightTint;
  static const Color success = AppTokens.success;
  static const Color warning = AppTokens.warning;
  static const Color danger = AppTokens.error;
  static const Color error = AppTokens.error;
  static const Color info = AppTokens.corporateBlue;
  static const Color errorRed = AppTokens.error;
  static const Color successGreen = AppTokens.success;
  static const Color warningOrange = AppTokens.warning;

  static ThemeData withSchoolBranding(
    ThemeData base,
    Map<String, dynamic> configuration,
  ) {
    final primary = _parseBrandColor(
      configuration['primary_brand_color'],
      base.colorScheme.primary,
    );
    final secondary = _parseBrandColor(
      configuration['secondary_brand_color'],
      base.colorScheme.tertiary,
    );
    final accent = _parseBrandColor(
      configuration['accent_color'],
      base.colorScheme.secondary,
    );
    return base.copyWith(
      primaryColor: primary,
      colorScheme: base.colorScheme.copyWith(
        primary: primary,
        secondary: accent,
        tertiary: secondary,
      ),
      appBarTheme: base.appBarTheme.copyWith(
        foregroundColor: primary,
        iconTheme: base.appBarTheme.iconTheme?.copyWith(color: primary),
        titleTextStyle: base.appBarTheme.titleTextStyle?.copyWith(
          color: primary,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: base.elevatedButtonTheme.style?.copyWith(
          backgroundColor: WidgetStatePropertyAll(accent),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: base.filledButtonTheme.style?.copyWith(
          backgroundColor: WidgetStatePropertyAll(secondary),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: base.iconButtonTheme.style?.copyWith(
          foregroundColor: WidgetStatePropertyAll(primary),
        ),
      ),
      dataTableTheme: base.dataTableTheme.copyWith(
        headingRowColor: WidgetStatePropertyAll(primary),
      ),
      dialogTheme: base.dialogTheme.copyWith(
        titleTextStyle: base.dialogTheme.titleTextStyle?.copyWith(
          color: primary,
        ),
      ),
    );
  }

  static Color _parseBrandColor(Object? value, Color fallback) {
    if (value is! String) return fallback;
    final hex = value.trim().replaceFirst('#', '');
    if (hex.length != 6 && hex.length != 8) return fallback;
    try {
      final parsed = int.parse(hex, radix: 16);
      return Color(hex.length == 6 ? 0xFF000000 | parsed : parsed);
    } catch (_) {
      return fallback;
    }
  }

  static const LinearGradient primaryGradient = AppColors.primaryGradient;
  static const LinearGradient accentGradient = AppColors.violetGradient;
  static const LinearGradient surfaceGradient = AppColors.surfaceGradient;

  static List<BoxShadow> get cardShadow => AppColors.shadowMd;
  static List<BoxShadow> get hoverShadow => AppColors.shadowHover;

  static TextTheme _textTheme(Color primaryText, Color secondaryText) {
    return TextTheme(
      displayLarge: _offlineFont(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: primaryText,
      ),
      displayMedium: _offlineFont(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: primaryText,
      ),
      displaySmall: _offlineFont(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: primaryText,
      ),
      headlineMedium: _offlineFont(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: primaryText,
      ),
      headlineSmall: _offlineFont(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: primaryText,
      ),
      titleLarge: _offlineFont(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: primaryText,
      ),
      titleMedium: _offlineFont(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: primaryText,
      ),
      titleSmall: _offlineFont(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: primaryText,
      ),
      bodyLarge: _offlineFont(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: primaryText,
      ),
      bodyMedium: _offlineFont(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: secondaryText,
      ),
      bodySmall: _offlineFont(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: secondaryText,
      ),
      labelLarge: _offlineFont(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: primaryText,
      ),
      labelMedium: _offlineFont(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: secondaryText,
      ),
      labelSmall: _offlineFont(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: secondaryText,
      ),
    );
  }

  static ThemeData get lightTheme {
    final textTheme = _textTheme(textDark, textSecondary);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTokens.radius12),
    );
    final buttonText = _offlineFont(fontSize: 15, fontWeight: FontWeight.w600);
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTokens.radius12),
      borderSide: const BorderSide(color: AppTokens.border, width: 1.5),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppTokens.royalBlue,
      scaffoldBackgroundColor: AppTokens.background,
      colorScheme: const ColorScheme.light(
        primary: AppTokens.royalBlue,
        onPrimary: AppTokens.white,
        secondary: AppTokens.orange,
        onSecondary: AppTokens.white,
        tertiary: AppTokens.corporateBlue,
        surface: AppTokens.white,
        onSurface: AppTokens.text,
        error: AppTokens.error,
        onError: AppTokens.white,
        outline: AppTokens.border,
      ),
      textTheme: textTheme,
      dividerTheme: const DividerThemeData(
        color: AppTokens.border,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppTokens.white,
        foregroundColor: AppTokens.royalBlue,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: _offlineFont(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppTokens.royalBlue,
        ),
        iconTheme: const IconThemeData(color: AppTokens.royalBlue, size: 24),
      ),
      cardTheme: CardThemeData(
        color: AppTokens.white,
        elevation: 1,
        shadowColor: AppTokens.royalBlue.withValues(alpha: 0.08),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radius16),
          side: const BorderSide(color: AppTokens.border, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTokens.orange,
          foregroundColor: AppTokens.white,
          disabledBackgroundColor: AppTokens.disabledFill,
          disabledForegroundColor: AppTokens.mutedText,
          elevation: 0,
          minimumSize: const Size(120, AppTokens.primaryButtonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space24),
          shape: shape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppTokens.white,
          foregroundColor: AppTokens.royalBlue,
          disabledBackgroundColor: AppTokens.disabledFill,
          disabledForegroundColor: AppTokens.mutedText,
          side: const BorderSide(color: AppTokens.royalBlue, width: 1.5),
          minimumSize: const Size(120, AppTokens.primaryButtonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space24),
          shape: shape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          backgroundColor: AppTokens.white,
          foregroundColor: AppTokens.royalBlue,
          disabledBackgroundColor: AppTokens.disabledFill,
          disabledForegroundColor: AppTokens.mutedText,
          minimumSize: const Size(120, AppTokens.primaryButtonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
          shape: shape,
          textStyle: buttonText,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppTokens.corporateBlue,
          foregroundColor: AppTokens.white,
          disabledBackgroundColor: AppTokens.disabledFill,
          disabledForegroundColor: AppTokens.mutedText,
          minimumSize: const Size(120, AppTokens.primaryButtonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space24),
          shape: shape,
          textStyle: buttonText,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: AppTokens.royalBlue,
          minimumSize: const Size(
            AppTokens.iconButtonSize,
            AppTokens.iconButtonSize,
          ),
          fixedSize: const Size(
            AppTokens.iconButtonSize,
            AppTokens.iconButtonSize,
          ),
          iconSize: 22,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radius10),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppTokens.inputFill,
        isDense: true,
        constraints: const BoxConstraints(minHeight: AppTokens.fieldHeight),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space16,
          vertical: AppTokens.space12,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: const BorderSide(
            color: AppTokens.corporateBlue,
            width: 1.5,
          ),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppTokens.error, width: 1.5),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: const BorderSide(color: AppTokens.error, width: 1.5),
        ),
        labelStyle: _offlineFont(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTokens.mutedText,
        ),
        hintStyle: _offlineFont(fontSize: 14, color: AppTokens.hintText),
        prefixIconColor: AppTokens.hintText,
        suffixIconColor: AppTokens.hintText,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppTokens.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radius16),
        ),
        titleTextStyle: _offlineFont(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppTokens.royalBlue,
        ),
        contentTextStyle: _offlineFont(fontSize: 14, color: AppTokens.text),
        actionsPadding: const EdgeInsets.fromLTRB(
          AppTokens.space24,
          AppTokens.space8,
          AppTokens.space24,
          AppTokens.space24,
        ),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStateProperty.all(AppTokens.royalBlue),
        headingTextStyle: _offlineFont(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppTokens.white,
        ),
        dataRowColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.hovered)
              ? AppTokens.lightTint
              : AppTokens.white,
        ),
        dataTextStyle: _offlineFont(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppTokens.text,
        ),
        dataRowMinHeight: 52,
        dataRowMaxHeight: 52,
        headingRowHeight: 48,
        dividerThickness: 1,
        horizontalMargin: AppTokens.space16,
        columnSpacing: AppTokens.space24,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTokens.corporateBlue,
        contentTextStyle: _offlineFont(fontSize: 14, color: AppTokens.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radius12),
        ),
        insetPadding: const EdgeInsets.all(AppTokens.space16),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppTokens.lightTint,
        selectedColor: AppTokens.royalBlue,
        disabledColor: AppTokens.disabledFill,
        secondarySelectedColor: AppTokens.corporateBlue,
        labelStyle: _offlineFont(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTokens.text,
        ),
        secondaryLabelStyle: _offlineFont(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTokens.white,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space12,
          vertical: AppTokens.space8,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radius10),
          side: const BorderSide(color: AppTokens.border),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppTokens.corporateBlue,
      ),
      hoverColor: AppTokens.lightTint,
      splashColor: AppTokens.corporateBlue.withValues(alpha: 0.08),
    );
  }

  static ThemeData get darkTheme {
    final darkColors = ColorScheme.dark(
      primary: AppTokens.royalBlue,
      onPrimary: AppTokens.white,
      secondary: AppTokens.orange,
      onSecondary: AppTokens.white,
      surface: AppColors.surfaceDark,
      onSurface: AppTokens.white,
      error: AppTokens.error,
      outline: AppColors.borderDark,
    );
    final base = lightTheme;
    final darkInputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppTokens.radius12),
      borderSide: BorderSide(color: AppColors.borderDark, width: 1.5),
    );
    return base.copyWith(
      brightness: Brightness.dark,
      primaryColor: AppTokens.royalBlue,
      scaffoldBackgroundColor: AppColors.backgroundDark,
      colorScheme: darkColors,
      dividerColor: AppColors.borderDark,
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: AppColors.surfaceDark,
        foregroundColor: AppTokens.white,
        titleTextStyle: _offlineFont(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppTokens.white,
        ),
        iconTheme: const IconThemeData(color: AppTokens.white, size: 24),
      ),
      cardTheme: base.cardTheme.copyWith(
        color: AppColors.surfaceDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radius16),
          side: BorderSide(color: AppColors.borderDark),
        ),
      ),
      textTheme: _textTheme(AppTokens.white, const Color(0xFFCBD5E1)),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        fillColor: AppColors.surfaceDark,
        border: darkInputBorder,
        enabledBorder: darkInputBorder,
        focusedBorder: darkInputBorder.copyWith(
          borderSide: const BorderSide(
            color: AppTokens.corporateBlue,
            width: 1.5,
          ),
        ),
        errorBorder: darkInputBorder.copyWith(
          borderSide: const BorderSide(color: AppTokens.error, width: 1.5),
        ),
        focusedErrorBorder: darkInputBorder.copyWith(
          borderSide: const BorderSide(color: AppTokens.error, width: 1.5),
        ),
        labelStyle: _offlineFont(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: const Color(0xFFCBD5E1),
        ),
        hintStyle: _offlineFont(fontSize: 14, color: const Color(0xFF9CA3AF)),
        prefixIconColor: const Color(0xFF9CA3AF),
        suffixIconColor: const Color(0xFF9CA3AF),
      ),
      dialogTheme: base.dialogTheme.copyWith(
        backgroundColor: AppColors.surfaceDark,
        titleTextStyle: _offlineFont(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppTokens.white,
        ),
        contentTextStyle: _offlineFont(
          fontSize: 14,
          color: const Color(0xFFCBD5E1),
        ),
      ),
      dataTableTheme: base.dataTableTheme.copyWith(
        dataRowColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.hovered)
              ? AppTokens.royalBlue
              : AppColors.surfaceDark,
        ),
        dataTextStyle: _offlineFont(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppTokens.white,
        ),
      ),
    );
  }
}
