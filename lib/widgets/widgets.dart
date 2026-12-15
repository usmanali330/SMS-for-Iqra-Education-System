import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import '../themes/app_theme.dart';
import '../themes/app_tokens.dart';

// Export new widgets
export 'reminder_widget.dart';
export 'notification_badge_widget.dart';
export 'school_info_header.dart';

// Loading Widget
class LoadingWidget extends StatelessWidget {
  final double size;
  final Color? color;

  const LoadingWidget({this.size = 40.0, this.color, super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: size,
        width: size,
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(
            color ?? AppTokens.corporateBlue,
          ),
          strokeWidth: 3.0,
        ),
      ),
    );
  }
}

// Custom App Bar (Premium Design)
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final VoidCallback? onBackPressed;
  final List<Widget>? actions;
  final bool showBackButton;

  const CustomAppBar({
    required this.title,
    this.onBackPressed,
    this.actions,
    this.showBackButton = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
      leading: showBackButton
          ? Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Center(
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                  onPressed:
                      onBackPressed ??
                      () {
                        final navigator = Navigator.of(context);
                        if (navigator.canPop()) {
                          navigator.pop();
                        } else {
                          context.go('/');
                        }
                      },
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.05),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            )
          : null,
      actions: actions != null ? [...actions!, const SizedBox(width: 8)] : null,
      backgroundColor: Theme.of(context).colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Divider(
          height: 1.0,
          thickness: 1.0,
          color: AppTheme.border.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);
}

// Custom Gradient Button (High-End Interaction)
class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isLoading;
  final double? width;
  final double height;
  final IconData? icon;

  const GradientButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.width,
    this.height = 52,
    this.icon,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      width: width,
      height: height,
      icon: icon,
    );
  }
}

// Modern Styled Button (Primary)
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final double? width;
  final double height;
  final IconData? icon;
  final Color? color;

  const PrimaryButton({
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.width,
    this.height = AppTokens.primaryButtonHeight,
    this.icon,
    this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final double? resolvedWidth =
        width != null && width!.isFinite && width! >= 120 ? width : null;

    final button = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color ?? AppTokens.orange,
        foregroundColor: AppTokens.white,
        disabledBackgroundColor: AppTokens.disabledFill,
        disabledForegroundColor: AppTokens.mutedText,
        minimumSize: Size(120, height),
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space24),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radius12),
        ),
      ),
      child: isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppTokens.white,
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: AppTokens.white, size: 20),
                  const SizedBox(width: AppTokens.space8),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppTokens.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),
    );
    return SizedBox(width: resolvedWidth, height: height, child: button);
  }
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final double height;
  final double? width;

  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = AppTokens.primaryButtonHeight,
    this.width,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: OutlinedButton(onPressed: onPressed, child: Text(label)),
  );
}

class ToolButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;
  final double? width;

  const ToolButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = AppTokens.primaryButtonHeight,
    this.width,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: FilledButton(
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20),
            const SizedBox(width: AppTokens.space8),
          ],
          Flexible(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    ),
  );
}

class DangerButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final double height;
  final double? width;

  const DangerButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = AppTokens.primaryButtonHeight,
    this.width,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTokens.error,
        foregroundColor: AppTokens.white,
        disabledBackgroundColor: AppTokens.disabledFill,
        disabledForegroundColor: AppTokens.mutedText,
        minimumSize: Size(120, height),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radius12),
        ),
      ),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    ),
  );
}

class CompactButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool danger;

  const CompactButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: AppTokens.compactButtonHeight,
    child: danger
        ? DangerButton(
            label: label,
            onPressed: onPressed,
            height: AppTokens.compactButtonHeight,
          )
        : ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTokens.orange,
              foregroundColor: AppTokens.white,
              disabledBackgroundColor: AppTokens.disabledFill,
              disabledForegroundColor: AppTokens.mutedText,
              minimumSize: const Size(0, AppTokens.compactButtonHeight),
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space12,
              ),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTokens.radius10),
              ),
              textStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
  );
}

// Feature Card (Alias for ModuleGridItem)
typedef FeatureCard = ModuleGridItem;

// Custom Text Field (Premium Redesign)
class CustomTextField extends StatefulWidget {
  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final int maxLines;
  final int minLines;
  final bool obscureText;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixIconPressed;
  final bool required;
  final bool enabled;
  final bool readOnly;
  final VoidCallback? onTap;
  final List<TextInputFormatter>? inputFormatters;
  final FocusNode? focusNode;

  const CustomTextField({
    this.label,
    this.hint,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.minLines = 1,
    this.obscureText = false,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixIconPressed,
    this.required = false,
    this.enabled = true,
    this.readOnly = false,
    this.onTap,
    this.inputFormatters,
    this.focusNode,
    super.key,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _obscureText;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.obscureText;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: widget.label!,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: _isFocused
                        ? AppTokens.corporateBlue
                        : AppTheme.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (widget.required)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(
                      color: AppTokens.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.fieldLabelGap),
        ],
        Focus(
          onFocusChange: (hasFocus) => setState(() => _isFocused = hasFocus),
          child: TextFormField(
            focusNode: widget.focusNode,
            controller: widget.controller,
            keyboardType: widget.keyboardType,
            maxLines: widget.obscureText ? 1 : widget.maxLines,
            minLines: widget.minLines,
            obscureText: _obscureText,
            validator: widget.validator,
            onChanged: widget.onChanged,
            onFieldSubmitted: widget.onSubmitted,
            inputFormatters: widget.inputFormatters,
            enabled: widget.enabled,
            readOnly: widget.readOnly,
            onTap: widget.onTap,
            style: Theme.of(context).textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: Theme.of(context).inputDecorationTheme.hintStyle,
              prefixIcon: widget.prefixIcon != null
                  ? Icon(
                      widget.prefixIcon,
                      size: 20,
                      color: _isFocused
                          ? AppTokens.corporateBlue
                          : AppTheme.textMuted,
                    )
                  : null,
              suffixIcon: widget.suffixIcon != null
                  ? IconButton(
                      icon: Icon(
                        widget.suffixIcon,
                        size: 20,
                        color: AppTheme.textMuted,
                      ),
                      onPressed: widget.onSuffixIconPressed,
                    )
                  : (widget.obscureText
                        ? IconButton(
                            icon: Icon(
                              _obscureText
                                  ? Icons.visibility_off_rounded
                                  : Icons.visibility_rounded,
                              size: 20,
                              color: AppTheme.textMuted,
                            ),
                            onPressed: () =>
                                setState(() => _obscureText = !_obscureText),
                          )
                        : null),
              fillColor: widget.enabled
                  ? AppTokens.inputFill
                  : AppTokens.disabledFill,
            ),
          ),
        ),
      ],
    );
  }
}

// Adaptive Date Picker (Enterprise Style)
class CustomDatePicker extends StatelessWidget {
  final String label;
  final DateTime? selectedDate;
  final Function(DateTime) onDateSelected;
  final bool required;
  final DateTime? firstDate;
  final DateTime? lastDate;

  const CustomDatePicker({
    required this.label,
    required this.selectedDate,
    required this.onDateSelected,
    this.required = false,
    this.firstDate,
    this.lastDate,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: label,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                  ),
                ),
                if (required)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(
                      color: AppTokens.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.fieldLabelGap),
        ],
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: selectedDate ?? DateTime.now(),
              firstDate: firstDate ?? DateTime(1900),
              lastDate: lastDate ?? DateTime(2100),
              builder: (context, child) {
                return Theme(
                  data: theme.copyWith(
                    colorScheme: isDark
                        ? theme.colorScheme
                        : theme.colorScheme.copyWith(
                            primary: AppTokens.corporateBlue,
                          ),
                  ),
                  child: child!,
                );
              },
            );
            if (date != null) onDateSelected(date);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space16,
              vertical: AppTokens.space12,
            ),
            decoration: BoxDecoration(
              color: AppTokens.inputFill,
              border: Border.all(color: AppTokens.border, width: 1.5),
              borderRadius: BorderRadius.circular(AppTokens.radius12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 20,
                  color: AppTheme.textMuted,
                ),
                const SizedBox(width: AppTokens.space8),
                Text(
                  selectedDate == null
                      ? 'Select Date'
                      : "${selectedDate!.day.toString().padLeft(2, '0')}/${selectedDate!.month.toString().padLeft(2, '0')}/${selectedDate!.year}",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: selectedDate == null
                        ? AppTheme.textMuted
                        : Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// Adaptive Form Grid
class AdaptiveFormGrid extends StatelessWidget {
  final List<Widget> children;
  final int crossAxisCount;
  final double spacing;

  const AdaptiveFormGrid({
    required this.children,
    this.crossAxisCount = 2,
    this.spacing = 16.0,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.of(context).size.width;
        final bool isMobile = maxWidth < 600;

        if (isMobile) {
          return Column(
            children: children
                .map(
                  (child) => Padding(
                    padding: EdgeInsets.only(bottom: spacing),
                    child: child,
                  ),
                )
                .toList(),
          );
        }

        final safeCrossAxisCount = crossAxisCount.clamp(1, children.length);
        final double availableWidth =
            maxWidth - (spacing * (safeCrossAxisCount - 1));
        final double itemWidth = (availableWidth / safeCrossAxisCount).clamp(
          180.0,
          maxWidth,
        );

        List<Widget> rows = [];
        for (var i = 0; i < children.length; i += safeCrossAxisCount) {
          List<Widget> rowChildren = [];
          for (
            var j = 0;
            j < safeCrossAxisCount && i + j < children.length;
            j++
          ) {
            rowChildren.add(SizedBox(width: itemWidth, child: children[i + j]));
          }
          rows.add(
            Padding(
              padding: EdgeInsets.only(bottom: spacing),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: rowChildren,
              ),
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }
}

// Custom Dropdown Field (Premium Redesign)
class CustomDropdown<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<T> items;
  final String Function(T) itemLabelBuilder;
  final ValueChanged<T?> onChanged;
  final bool required;
  final String? hint;
  final String? Function(T?)? validator;

  const CustomDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabelBuilder,
    required this.onChanged,
    this.required = false,
    this.hint,
    this.validator,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final uniqueItems = <T>[];
    for (final item in items) {
      if (item != null && !uniqueItems.contains(item)) {
        uniqueItems.add(item);
      }
    }

    final selectedMatches = value == null
        ? 0
        : uniqueItems.where((item) => item == value).length;
    final T? safeValue = selectedMatches == 1 ? value : null;
    final bool hasItems = uniqueItems.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: label,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppTheme.textSecondary
                        : AppTheme.textSecondary,
                  ),
                ),
                if (required)
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(
                      color: AppTokens.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.fieldLabelGap),
        ],
        DropdownButtonFormField<T>(
          key: ValueKey<Object?>(
            '$label|$safeValue|${uniqueItems.map((item) => item.hashCode).join(",")}',
          ),
          initialValue: safeValue,
          items: uniqueItems
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(
                    itemLabelBuilder(item),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              )
              .toList(),
          onChanged: hasItems ? onChanged : null,
          validator: validator,
          isExpanded: true,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Theme.of(context).textTheme.bodyLarge?.color,
          ),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppTheme.textMuted,
          ),
          decoration: InputDecoration(
            hintText: hint,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space16,
              vertical: AppTokens.space12,
            ),
          ),
          dropdownColor: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
      ],
    );
  }
}

// Module Grid Item (Premium Enterprise Style)
class ModuleGridItem extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const ModuleGridItem({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
    super.key,
  });

  @override
  State<ModuleGridItem> createState() => _ModuleGridItemState();
}

class _ModuleGridItemState extends State<ModuleGridItem> {
  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 184),
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radius16),
          side: const BorderSide(color: AppTokens.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(AppTokens.radius16),
          hoverColor: AppTokens.lightTint,
          focusColor: AppTokens.lightTint,
          splashColor: AppTokens.corporateBlue.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.cardPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTokens.lightTint,
                    borderRadius: BorderRadius.circular(AppTokens.radius10),
                  ),
                  child: Icon(
                    widget.icon,
                    color: AppTheme.primaryBlue,
                    size: 24,
                  ),
                ),
                const SizedBox(height: AppTokens.space12),
                Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppTokens.space8),
                Text(
                  widget.description,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Module Header (Premium Enterprise Redesign)
class ModuleHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<Widget>? actions;
  final bool showBackButton;
  final VoidCallback? onBackTap;

  const ModuleHeader({
    required this.title,
    required this.subtitle,
    this.actions,
    this.showBackButton = false,
    this.onBackTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final bool isMobile = MediaQuery.of(context).size.width < 600;
    final bool isTablet =
        MediaQuery.of(context).size.width >= 600 &&
        MediaQuery.of(context).size.width < 1024;
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.only(bottom: isMobile ? 8 : 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: theme.dividerColor.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showBackButton) ...[
                Center(
                  child: IconButton(
                    onPressed:
                        onBackTap ??
                        () {
                          final navigator = Navigator.of(context);
                          if (navigator.canPop()) {
                            navigator.pop();
                          } else {
                            context.go('/');
                          }
                        },
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 20,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: theme.colorScheme.onSurface.withValues(
                        alpha: 0.05,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTokens.radius10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppTokens.space8),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                        fontSize: isMobile ? 18 : (isTablet ? 21 : 24),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isMobile && actions != null) ...[
                const SizedBox(width: AppTokens.space8),
                Wrap(
                  spacing: AppTokens.space8,
                  runSpacing: AppTokens.space4,
                  alignment: WrapAlignment.end,
                  children: actions!,
                ),
              ],
            ],
          ),
          if (isMobile && actions != null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: AppTokens.space8,
              runSpacing: AppTokens.space4,
              children: actions!,
            ),
          ],
        ],
      ),
    );
  }
}

// Data Table Header (Enterprise Style)
class DataTableHeader extends StatelessWidget {
  final List<String> columns;
  final List<double>? columnWidths;
  final bool showActions;

  const DataTableHeader({
    required this.columns,
    this.columnWidths,
    this.showActions = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile =
        MediaQuery.of(context).size.width < 600 && columnWidths == null;
    final isTablet =
        MediaQuery.of(context).size.width >= 600 &&
        MediaQuery.of(context).size.width < 1024;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 8 : 10,
        vertical: isMobile ? 7 : 8,
      ),
      decoration: BoxDecoration(
        color: AppTokens.royalBlue,
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: isMobile
          ? Wrap(
              spacing: 6,
              runSpacing: 3,
              children: columns.asMap().entries.map((entry) {
                final col = entry.value;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppTokens.corporateBlue,
                    borderRadius: BorderRadius.circular(AppTokens.radius10),
                  ),
                  child: Text(
                    col.toUpperCase(),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      letterSpacing: 0.2,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: AppTokens.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
            )
          : Row(
              children: columns.asMap().entries.map((entry) {
                final col = entry.value;
                final width =
                    columnWidths != null && entry.key < columnWidths!.length
                    ? columnWidths![entry.key]
                    : (isTablet ? 112.0 : 132.0);
                return SizedBox(
                  width: width,
                  child: Text(
                    col.toUpperCase(),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      letterSpacing: 0,
                      fontWeight: FontWeight.w700,
                      color: AppTokens.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
            ),
    );
  }
}

// Data Table Row (Enterprise Style)
class DataTableRow extends StatelessWidget {
  final List<String> values;
  final bool isEven;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;
  final VoidCallback? onMarkPaid;
  final List<double>? columnWidths;
  final Color? backgroundColor;
  final bool showActions;

  const DataTableRow({
    required this.values,
    this.isEven = false,
    this.onTap,
    this.onDelete,
    this.onEdit,
    this.onMarkPaid,
    this.columnWidths,
    this.backgroundColor,
    this.showActions = false,
    super.key,
  });

  List<Widget> _actionButtons() {
    final buttons = <Widget>[];
    if (onMarkPaid != null) {
      buttons.add(
        IconButton(
          icon: const Icon(
            Icons.check_circle_outline,
            size: 20,
            color: AppTheme.success,
          ),
          tooltip: 'Mark as paid',
          onPressed: onMarkPaid,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(
            width: AppTokens.compactIconButtonSize,
            height: AppTokens.compactIconButtonSize,
          ),
        ),
      );
    }
    if (onEdit != null) {
      buttons.add(
        IconButton(
          icon: const Icon(
            Icons.edit_outlined,
            size: 20,
            color: AppTokens.royalBlue,
          ),
          tooltip: 'Edit',
          onPressed: onEdit,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(
            width: AppTokens.compactIconButtonSize,
            height: AppTokens.compactIconButtonSize,
          ),
        ),
      );
    }
    if (onDelete != null) {
      buttons.add(
        IconButton(
          icon: const Icon(
            Icons.delete_outline,
            size: 20,
            color: AppTheme.danger,
          ),
          tooltip: 'Delete',
          onPressed: onDelete,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(
            width: AppTokens.compactIconButtonSize,
            height: AppTokens.compactIconButtonSize,
          ),
        ),
      );
    }
    return buttons;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile =
        MediaQuery.of(context).size.width < 600 && columnWidths == null;
    final isTablet =
        MediaQuery.of(context).size.width >= 600 &&
        MediaQuery.of(context).size.width < 1024;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      hoverColor: AppTokens.lightTint,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? AppTokens.space8 : AppTokens.space8,
          vertical: AppTokens.space6,
        ),
        decoration: BoxDecoration(
          color:
              backgroundColor ??
              (isEven
                  ? (isDark
                        ? theme.colorScheme.surface.withValues(alpha: 0.3)
                        : AppTokens.white)
                  : (isDark ? theme.colorScheme.surface : AppTokens.white)),
          border: Border(
            bottom: BorderSide(
              color: theme.dividerColor.withValues(alpha: 0.5),
            ),
          ),
        ),
        child: isMobile
            ? Wrap(
                spacing: AppTokens.space6,
                runSpacing: AppTokens.space6,
                children: values.asMap().entries.map((entry) {
                  final index = entry.key;
                  final val = entry.value;

                  Widget child = Text(
                    val,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  );

                  if (_actionButtons().isNotEmpty &&
                      index == values.length - 1) {
                    final actionButtons = _actionButtons();
                    child = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: child),
                        const SizedBox(width: AppTokens.space4),
                        ...actionButtons,
                      ],
                    );
                  }

                  final mobileCellWidth =
                      columnWidths != null && index < columnWidths!.length
                      ? columnWidths![index]
                      : (MediaQuery.of(context).size.width - 56)
                            .clamp(150.0, 360.0)
                            .toDouble();
                  return SizedBox(width: mobileCellWidth, child: child);
                }).toList(),
              )
            : Row(
                children: values.asMap().entries.map((entry) {
                  final index = entry.key;
                  final val = entry.value;
                  final width =
                      columnWidths != null && index < columnWidths!.length
                      ? columnWidths![index]
                      : (isTablet ? 120.0 : 150.0);
                  Widget child = Text(
                    val,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    overflow: TextOverflow.ellipsis,
                  );

                  if (_actionButtons().isNotEmpty &&
                      index == values.length - 1) {
                    child = Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(child: child),
                        ..._actionButtons(),
                      ],
                    );
                  }

                  return SizedBox(width: width, child: child);
                }).toList(),
              ),
      ),
    );
  }
}

// Empty State Widget (Premium)
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? buttonLabel;
  final VoidCallback? onButtonPressed;
  final VoidCallback? onRetry;

  const EmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.buttonLabel,
    this.onButtonPressed,
    this.onRetry,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTokens.lightTint,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: AppTokens.royalBlue),
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color,
                height: 1.3,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (buttonLabel != null && onButtonPressed != null) ...[
              const SizedBox(height: 12),
              PrimaryButton(
                label: buttonLabel!,
                onPressed: onButtonPressed!,
                width: 200,
              ),
            ],
            if (onRetry != null) ...[
              const SizedBox(height: 12),
              PrimaryButton(label: 'Go Back', onPressed: onRetry!, width: 200),
            ],
          ],
        ),
      ),
    );
  }
}

// Section Title Widget
class SectionTitle extends StatelessWidget {
  final String title;
  final EdgeInsets padding;
  final Widget? trailing;

  const SectionTitle({
    required this.title,
    this.padding = const EdgeInsets.fromLTRB(12, 12, 12, 8),
    this.trailing,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

// InfoCard Widget (Premium Enterprise Redesign)
class InfoCard extends StatefulWidget {
  final String label;
  final String value;
  final IconData? icon;
  final Color? color;
  final VoidCallback? onTap;

  const InfoCard({
    required this.label,
    required this.value,
    this.icon,
    this.color,
    this.onTap,
    super.key,
  });

  @override
  State<InfoCard> createState() => _InfoCardState();
}

class _InfoCardState extends State<InfoCard> {
  @override
  Widget build(BuildContext context) {
    final themeColor = widget.color ?? AppTheme.primaryBlue;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: AppTokens.infoCardMinHeight),
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radius16),
          side: const BorderSide(color: AppTokens.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(AppTokens.radius16),
          hoverColor: themeColor.withValues(alpha: 0.04),
          focusColor: themeColor.withValues(alpha: 0.06),
          splashColor: themeColor.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.cardPadding),
            child: Row(
              children: [
                if (widget.icon != null) ...[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: themeColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(widget.icon, size: 24, color: themeColor),
                  ),
                  const SizedBox(width: AppTokens.space16),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.label.toUpperCase(),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: AppTokens.space8),
                      Text(
                        widget.value,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontSize: 22,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (widget.onTap != null)
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: AppTheme.textMuted.withValues(alpha: 0.5),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
