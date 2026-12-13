import 'package:flutter/material.dart';

import '../theming/app_theme.dart';
import 'glass_surface.dart';

/// Translucent glass-styled card without [BackdropFilter].
///
/// Safe to use inside scrollable lists, grids, and dashboards where per-item
/// live blurs would degrade frame times.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.margin,
    this.onTap,
    this.color,
    this.gradient,
    this.borderRadius,
    this.borderColor,
    this.borderWidth = AppGlass.borderWidth,
    this.boxShadow,
    this.showBorder = true,
    this.showShadow = true,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? color;
  final Gradient? gradient;
  final BorderRadius? borderRadius;
  final Color? borderColor;
  final double borderWidth;
  final List<BoxShadow>? boxShadow;
  final bool showBorder;
  final bool showShadow;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final BorderRadius effectiveRadius =
        borderRadius ?? BorderRadius.circular(AppRadius.xl);

    final BoxDecoration decoration = BoxDecoration(
      color: gradient == null ? (color ?? c.glassFill) : null,
      gradient: gradient,
      borderRadius: effectiveRadius,
      border: showBorder
          ? Border.all(
              color: borderColor ?? c.glassBorder,
              width: borderWidth,
            )
          : null,
    );

    final Widget content = Padding(padding: padding, child: child);

    Widget card = onTap == null
        ? DecoratedBox(decoration: decoration, child: content)
        : DecoratedBox(
            decoration: decoration,
            child: ClipRRect(
              borderRadius: effectiveRadius,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: effectiveRadius,
                  child: Semantics(
                    button: true,
                    label: semanticLabel,
                    child: content,
                  ),
                ),
              ),
            ),
          );

    if (showShadow) {
      card = CustomPaint(
        painter: GlassOuterShadowPainter(
          borderRadius: effectiveRadius,
          shadows: boxShadow ?? AppShadows.glass(c),
        ),
        child: card,
      );
    }

    if (margin != null) {
      card = Padding(padding: margin!, child: card);
    }

    return card;
  }
}
