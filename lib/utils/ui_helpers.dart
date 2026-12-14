import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_theme.dart';

/// Soft frosted glass container reserved for floating map chrome.
/// [enableBlur] defaults to `false` for GPU thermal protection over active maps.
class PremiumGlass extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool enableBlur;

  const PremiumGlass({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(22)),
    this.padding,
    this.onTap,
    this.enableBlur = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final decoration = BoxDecoration(
      color: enableBlur
          ? colors.glassTint
          : colors.surface.withValues(alpha: isDark ? 0.94 : 0.96),
      borderRadius: borderRadius,
      border: Border.all(
        color: colors.hairlineBorder,
        width: 1.0,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.06),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    );

    final content = Container(
      padding: padding,
      decoration: decoration,
      child: child,
    );

    final glassContent = ClipRRect(
      borderRadius: borderRadius,
      child: enableBlur
          ? BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
              child: content,
            )
          : content,
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          child: glassContent,
        ),
      );
    }
    return glassContent;
  }
}

/// Pure tonal separation card (zero blur) for lists, analytics, and sheet sections.
class EditorialCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool elevated;
  final BorderRadius? borderRadius;
  final Color? borderColor;

  const EditorialCard({
    super.key,
    required this.child,
    this.padding = AppTheme.paddingCard,
    this.onTap,
    this.elevated = false,
    this.borderRadius,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = borderRadius ?? AppTheme.borderRadiusCard;

    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: elevated ? colors.surfaceElevated : colors.surface,
        borderRadius: radius,
        border: Border.all(
          color: borderColor ?? colors.hairlineBorder,
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return box;

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: box,
      ),
    );
  }
}

enum EditorialButtonVariant { primary, secondary, danger, ghost }

/// Pill-shaped editorial action button aligned with Smart Klip's monochrome CTAs.
class EditorialPillButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final EditorialButtonVariant variant;
  final bool isLoading;
  final bool expand;
  final EdgeInsetsGeometry padding;

  const EditorialPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = EditorialButtonVariant.primary,
    this.isLoading = false,
    this.expand = false,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    final (Color bg, Color fg, Color? border) = switch (variant) {
      EditorialButtonVariant.primary => (
          colors.pillPrimaryBg,
          colors.pillPrimaryFg,
          null,
        ),
      EditorialButtonVariant.secondary => (
          colors.pillSecondaryBg,
          colors.pillSecondaryFg,
          colors.hairlineBorder,
        ),
      EditorialButtonVariant.danger => (
          colors.statusDanger,
          Colors.white,
          null,
        ),
      EditorialButtonVariant.ghost => (
          Colors.transparent,
          colors.inkPrimary,
          colors.hairlineBorder,
        ),
    };

    final effectiveOnPressed = isLoading || onPressed == null
        ? null
        : () {
            HapticFeedback.selectionClick();
            onPressed!();
          };

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading)
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          )
        else if (icon != null)
          Icon(icon, size: 18, color: fg),
        if (isLoading || icon != null) const SizedBox(width: 8),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.title(
              fontSize: 14,
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );

    final button = Material(
      color: effectiveOnPressed == null ? bg.withValues(alpha: 0.5) : bg,
      shape: StadiumBorder(
        side: border != null
            ? BorderSide(color: border, width: 0.9)
            : BorderSide.none,
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: effectiveOnPressed,
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Standardized bottom sheet shell with drag handle, keyboard padding, and hairline edge.
class EditorialSheetContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const EditorialSheetContainer({
    super.key,
    required this.child,
    this.padding = AppTheme.paddingModal,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppTheme.borderRadiusSheet,
            border: Border(
              top: BorderSide(color: colors.hairlineBorder, width: 1.0),
            ),
          ),
          child: Padding(
            padding: padding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 18),
                    decoration: BoxDecoration(
                      color: colors.inkSecondary.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Flexible(child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Standardized modal header pairing an optional icon badge with an editorial serif title.
class EditorialSheetHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;
  final Widget? trailing;

  const EditorialSheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final resolvedIconColor = iconColor ?? colors.inkPrimary;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: resolvedIconColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: resolvedIconColor.withValues(alpha: 0.22),
                width: 0.8,
              ),
            ),
            child: Icon(icon, color: resolvedIconColor, size: 20),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.editorialHeadline(
                  fontSize: 22,
                  color: colors.inkPrimary,
                ),
              ),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: AppTextStyles.body(
                    fontSize: 13,
                    color: colors.inkSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Standardized telemetry/analytics stat tile with tabular figures.
class EditorialStatTile extends StatelessWidget {
  final String label;
  final String value;
  final String? unit;
  final IconData? icon;
  final Color? accentColor;

  const EditorialStatTile({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.icon,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return EditorialCard(
      elevated: true,
      borderRadius: AppTheme.borderRadiusInner,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 14,
                  color: accentColor ?? colors.inkSecondary,
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.hudLabel(
                    fontSize: 10,
                    color: colors.inkSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.monoMetric(
                    fontSize: 20,
                    color: accentColor ?? colors.inkPrimary,
                  ),
                ),
              ),
              if (unit != null && unit!.isNotEmpty) ...[
                const SizedBox(width: 4),
                Text(
                  unit!,
                  style: AppTextStyles.caption(
                    fontSize: 11,
                    color: colors.inkSecondary,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// Compact pill badge for status indicators and counts.
class EditorialBadge extends StatelessWidget {
  final String label;
  final Color? color;
  final IconData? icon;

  const EditorialBadge({
    super.key,
    required this.label,
    this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final effectiveColor = color ?? colors.inkPrimary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: effectiveColor.withValues(alpha: 0.12),
        borderRadius: AppTheme.borderRadiusPill,
        border: Border.all(
          color: effectiveColor.withValues(alpha: 0.24),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: effectiveColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTextStyles.caption(
              fontSize: 11,
              color: effectiveColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Lightweight circular floating button for map overlays (no BackdropFilter).
class EditorialMapButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final double size;
  final Color? backgroundColor;

  const EditorialMapButton({
    super.key,
    required this.child,
    required this.onTap,
    this.size = 44.0,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: backgroundColor ??
            colors.surface.withValues(alpha: isDark ? 0.94 : 0.96),
        border: Border.all(color: colors.hairlineBorder, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: size,
            height: size,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
