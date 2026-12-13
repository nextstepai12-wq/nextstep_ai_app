import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theming/app_theme.dart';

/// Canonical NextStep glass backdrop: `#EDF1F9` canvas (or dark surface) with
/// three solid, sharp-edged circles (`#1E3A8A`, `#2DD4BF`, `#818CF8` in light
/// mode) isolated in a [RepaintBoundary] behind [child].
///
/// Set [showTopCircle] to false on screens with a standard light/dark [AppBar]
/// so the top navy circle does not sit behind dark foreground chrome.
class GlassBackground extends StatelessWidget {
  const GlassBackground({
    super.key,
    required this.child,
    this.backgroundColor,
    this.showTopCircle = true,
    this.withBackdropGroup = true,
  });

  final Widget child;
  final Color? backgroundColor;
  final bool showTopCircle;
  final bool withBackdropGroup;

  static const Color lightCanvas = Color(0xFFEDF1F9);

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final Color canvas =
        backgroundColor ?? (c.isDark ? c.background : lightCanvas);
    final Color navyCircle =
        c.isDark ? const Color(0xFF172D6B) : const Color(0xFF1E3A8A);
    final Color tealCircle =
        c.isDark ? const Color(0xFF0F766E) : const Color(0xFF2DD4BF);
    final Color indigoCircle =
        c.isDark ? const Color(0xFF4338CA) : const Color(0xFF818CF8);

    Widget content = child;
    if (withBackdropGroup && BackdropGroup.of(context) == null) {
      content = BackdropGroup(child: content);
    }

    return ColoredBox(
      color: canvas,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double maxWidth = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : MediaQuery.sizeOf(context).width;
          final double topCircleSize = math.max(540, maxWidth + 150);

          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              RepaintBoundary(
                child: IgnorePointer(
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      if (showTopCircle)
                        PositionedDirectional(
                          top: -200,
                          start: -90,
                          child: _SolidCircle(
                            size: topCircleSize,
                            color: navyCircle,
                          ),
                        ),
                      PositionedDirectional(
                        top: showTopCircle ? 250 : 120,
                        end: -90,
                        child: _SolidCircle(
                          size: 230,
                          color: tealCircle,
                        ),
                      ),
                      PositionedDirectional(
                        top: showTopCircle ? 580 : 480,
                        start: -70,
                        child: _SolidCircle(
                          size: 220,
                          color: indigoCircle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              content,
            ],
          );
        },
      ),
    );
  }
}

class _SolidCircle extends StatelessWidget {
  const _SolidCircle({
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
          color: color,
        ),
      ),
    );
  }
}
