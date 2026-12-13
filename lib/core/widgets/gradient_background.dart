import 'package:flutter/material.dart';

import '../theming/app_theme.dart';
import 'glass_background.dart';

class GradientBackground extends StatelessWidget {
  const GradientBackground({
    super.key,
    required this.child,
    this.showTopCircle = true,
  });

  final Widget child;
  final bool showTopCircle;

  @override
  Widget build(BuildContext context) {
    return GlassBackground(
      showTopCircle: showTopCircle,
      child: child,
    );
  }
}

class AppBackgroundOrb extends StatelessWidget {
  const AppBackgroundOrb({
    super.key,
    required this.size,
    this.color,
    this.opacity = 0.14,
    this.alignment = AlignmentDirectional.topEnd,
  });

  final double size;
  final Color? color;
  final double opacity;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    return Align(
      alignment: alignment,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (color ?? c.primary).withValues(alpha: opacity),
          ),
        ),
      ),
    );
  }
}
