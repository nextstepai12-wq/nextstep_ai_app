import 'package:flutter/material.dart';

import '../theming/app_theme.dart';

/// Static layered backdrop with soft navy and teal radial blobs behind [child].
///
/// The decorative blob layer is isolated in a [RepaintBoundary] so scrolling or
/// animating foreground content does not trigger background repaints.
class GlassBackground extends StatelessWidget {
  const GlassBackground({
    super.key,
    required this.child,
    this.backgroundColor,
  });

  final Widget child;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;

    return ColoredBox(
      color: backgroundColor ?? c.background,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          RepaintBoundary(
            child: IgnorePointer(
              child: _StaticGlassBlobs(
                primaryColor: c.glassBlobPrimary,
                accentColor: c.glassBlobAccent,
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _StaticGlassBlobs extends StatelessWidget {
  const _StaticGlassBlobs({
    required this.primaryColor,
    required this.accentColor,
  });

  final Color primaryColor;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        PositionedDirectional(
          top: -90,
          start: -80,
          child: _SoftBlob(size: 320, color: primaryColor),
        ),
        PositionedDirectional(
          top: 150,
          end: -100,
          child: _SoftBlob(size: 280, color: accentColor),
        ),
        PositionedDirectional(
          bottom: 110,
          start: -90,
          child: _SoftBlob(
            size: 260,
            color: primaryColor.withValues(alpha: primaryColor.a * 0.72),
          ),
        ),
        PositionedDirectional(
          bottom: -80,
          end: -60,
          child: _SoftBlob(
            size: 250,
            color: accentColor.withValues(alpha: accentColor.a * 0.85),
          ),
        ),
      ],
    );
  }
}

class _SoftBlob extends StatelessWidget {
  const _SoftBlob({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[
              color,
              color.withValues(alpha: color.a * 0.35),
              color.withValues(alpha: 0),
            ],
            stops: const <double>[0.0, 0.52, 1.0],
          ),
        ),
      ),
    );
  }
}
