import 'dart:ui';

import 'package:flutter/material.dart';

import '../theming/app_theme.dart';

/// Frosted glass surface backed by a clipped [BackdropFilter.grouped] or
/// standalone [BackdropFilter].
///
/// Use [grouped] = true when panels share a static [BackdropGroup], and
/// [grouped] = false for floating chrome (such as bottom navigation) over
/// independently scrolling content.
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
    this.grouped = true,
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
  final bool grouped;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final double sigma = blurSigma ?? c.glassBlurSigma;
    final ImageFilter filter = ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);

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
      child: grouped
          ? BackdropFilter.grouped(
              filter: filter,
              enabled: enabled,
              child: surface,
            )
          : BackdropFilter(
              filter: filter,
              enabled: enabled,
              child: surface,
            ),
    );

    if (grouped && BackdropGroup.of(context) == null) {
      surface = BackdropGroup(child: surface);
    }

    if (showShadow) {
      surface = CustomPaint(
        painter: GlassOuterShadowPainter(
          borderRadius: borderRadius,
          shadows: boxShadow ?? AppShadows.glass(c),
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

/// Paints [shadows] only outside [borderRadius] so translucent glass panels do
/// not have their interior darkened by an underlying shadow fill.
class GlassOuterShadowPainter extends CustomPainter {
  const GlassOuterShadowPainter({
    required this.borderRadius,
    required this.shadows,
  });

  final BorderRadius borderRadius;
  final List<BoxShadow> shadows;

  @override
  void paint(Canvas canvas, Size size) {
    final RRect cardRRect = borderRadius.toRRect(Offset.zero & size);
    final Rect clipBounds = (Offset.zero & size).inflate(120);
    final Path clipPath = Path.combine(
      PathOperation.difference,
      Path()..addRect(clipBounds),
      Path()..addRRect(cardRRect),
    );
    canvas.save();
    canvas.clipPath(clipPath);
    for (final BoxShadow shadow in shadows) {
      final Paint paint = shadow.toPaint();
      final RRect shadowRRect =
          cardRRect.shift(shadow.offset).inflate(shadow.spreadRadius);
      canvas.drawRRect(shadowRRect, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(GlassOuterShadowPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.shadows != shadows;
}
