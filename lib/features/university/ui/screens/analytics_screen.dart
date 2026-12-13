import 'package:flutter/material.dart';
import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';
import 'package:nextstep_ai_app/core/widgets/glass_surface.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    return Scaffold(
      backgroundColor: c.isDark ? c.background : GlassBackground.lightCanvas,
      body: const GlassBackground(
        showTopCircle: false,
        child: Center(
          child: GlassSurface(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Text('Analytics Screen'),
          ),
        ),
      ),
    );
  }
}
