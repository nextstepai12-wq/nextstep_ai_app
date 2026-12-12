import 'dart:ui';

import 'package:flutter/material.dart';

import '../theming/app_theme.dart';

/// Frosted glass surface backed by a clipped [BackdropFilter.grouped].
///
/// Use sparingly—only for navigation chrome, pinned headers, bottom sheets,
/// and dialogs. Never place inside scrolling list or grid items; use
/// [GlassCard] instead.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadius.xl)),
    this.padding,
    this.margin,
    this.color,
    this.borderColor,
    this.borderWidth = AppGlass.borderWidth,
    this.blurSigma,
    this.boxShadow,
    this.showBorder = true,
    this.showShadow = true,
    this.enabled = true,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? color;
  final Color? borderColor;
  final double borderWidth;
  final double? blurSigma;
  final List<BoxShadow>? boxShadow;
  final bool showBorder;
  final bool showShadow;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final double sigma = blurSigma ?? c.glassBlurSigma;

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? c.glassFill,
        borderRadius: borderRadius,
        border: showBorder
            ? Border.all(
                color: borderColor ?? c.glassBorder,
                width: borderWidth,
              )
            : null,
      ),
      child: padding != null ? Padding(padding: padding!, child: child) : child,
    );

    surface = ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter.grouped(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        enabled: enabled,
        child: surface,
      ),
    );

    if (BackdropGroup.of(context) == null) {
      surface = BackdropGroup(child: surface);
    }

    if (showShadow) {
      surface = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: boxShadow ?? AppShadows.glass(c),
        ),
        child: surface,
      );
    }

    if (margin != null) {
      surface = Padding(padding: margin!, child: surface);
    }

    return surface;
  }
}
