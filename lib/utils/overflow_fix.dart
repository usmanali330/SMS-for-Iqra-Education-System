import 'package:flutter/material.dart';

/// Overflow prevention utilities for Flutter widgets
/// Use these helpers to prevent common overflow errors
class OverflowFix {
  /// Wrap any widget to prevent overflow
  /// Automatically handles keyboard, text, and layout overflow
  static Widget preventOverflow({
    required Widget child,
    bool scrollable = true,
    bool safeArea = true,
    EdgeInsets? padding,
  }) {
    Widget wrapped = child;

    // Add padding if specified
    if (padding != null) {
      wrapped = Padding(padding: padding, child: wrapped);
    }

    // Wrap in SafeArea
    if (safeArea) {
      wrapped = SafeArea(child: wrapped);
    }

    // Wrap in SingleChildScrollView for scrollable content
    if (scrollable) {
      wrapped = SingleChildScrollView(child: wrapped);
    }

    return wrapped;
  }

  /// Create a responsive text widget that never overflows
  static Text responsiveText({
    required String text,
    required TextStyle style,
    int maxLines = 1,
    TextOverflow overflow = TextOverflow.ellipsis,
    TextAlign? textAlign,
  }) {
    return Text(
      text,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
    );
  }

  /// Create a dialog that fits on any screen
  static Widget responsiveDialog({
    required BuildContext context,
    required Widget child,
    double? maxWidth,
    EdgeInsets? padding,
  }) {
    final mediaQuery = MediaQuery.of(context);
    final isMobile = mediaQuery.size.width < 600;
    final isTablet =
        mediaQuery.size.width >= 600 && mediaQuery.size.width < 1024;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : (isTablet ? 32 : 48),
        vertical: isMobile ? 24 : 32,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth ?? (isMobile ? double.infinity : 600),
          maxHeight: mediaQuery.size.height * 0.85,
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: padding ?? const EdgeInsets.all(24),
            child: child,
          ),
        ),
      ),
    );
  }

  /// Fix keyboard overflow - ensures input fields are visible when keyboard appears
  static Widget keyboardAwareLayout({
    required BuildContext context,
    required Widget child,
    bool resizeToAvoidBottomInset = true,
  }) {
    return Scaffold(
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  /// Create responsive grid that adapts to screen size
  static Widget responsiveGrid({
    required BuildContext context,
    required List<Widget> children,
    double crossAxisSpacing = 16,
    double mainAxisSpacing = 16,
    double? childAspectRatio,
  }) {
    final width = MediaQuery.of(context).size.width;

    int crossAxisCount;
    if (width >= 1200) {
      crossAxisCount = 4;
    } else if (width >= 800) {
      crossAxisCount = 3;
    } else if (width >= 600) {
      crossAxisCount = 2;
    } else {
      crossAxisCount = 1;
    }

    return GridView.count(
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: crossAxisSpacing,
      mainAxisSpacing: mainAxisSpacing,
      childAspectRatio: childAspectRatio ?? 1.5,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: children,
    );
  }

  /// Wrap Row to prevent overflow - converts to Column on mobile
  static Widget responsiveRow({
    required BuildContext context,
    required List<Widget> children,
    double breakpoint = 600,
    MainAxisAlignment mainAxisAlignment = MainAxisAlignment.start,
    CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center,
    double? spacing,
    double? runSpacing,
  }) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < breakpoint;

    if (isMobile) {
      return Column(
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: crossAxisAlignment,
        children: children,
      );
    }

    return Row(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: crossAxisAlignment,
      children: spacing != null
          ? [
              for (int i = 0; i < children.length; i++) ...[
                if (i > 0) SizedBox(width: spacing),
                children[i],
              ],
            ]
          : children,
    );
  }

  /// Fix table overflow - makes tables scrollable horizontally
  static Widget scrollableTable({
    required Widget child,
    BuildContext? context,
    double minHeight = 200,
    List<double>? columnWidths,
    Color? backgroundColor,
  }) {
    final screenWidth = context != null
        ? MediaQuery.sizeOf(context).width
        : MediaQueryData.fromView(
            WidgetsBinding.instance.platformDispatcher.views.first,
          ).size.width;
    final fallbackWidth = (screenWidth - 48).clamp(280.0, double.infinity);
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : fallbackWidth;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: availableWidth.clamp(280.0, double.infinity),
            ),
            child: child,
          ),
        );
      },
    );
  }

  /// Prevent card overflow with proper constraints
  static Widget constrainedCard({
    required Widget child,
    double? maxWidth,
    double? maxHeight,
    EdgeInsets? padding,
    BorderRadius? borderRadius,
  }) {
    return Card(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth ?? double.infinity,
          maxHeight: maxHeight ?? double.infinity,
        ),
        child: Padding(
          padding: padding ?? const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }
}
