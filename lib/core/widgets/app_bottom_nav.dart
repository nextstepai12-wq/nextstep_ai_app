import 'package:flutter/material.dart';

import '../theming/app_theme.dart';
import 'glass_surface.dart';

class AppNavItem {
  const AppNavItem({
    required this.icon,
    required this.label,
    this.semanticLabel,
  });

  final IconData icon;
  final String label;
  final String? semanticLabel;
}

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onChanged,
  });

  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final Color activeColor = c.isDark ? c.primaryText : c.primary;
    final Color activePillColor =
        c.primary.withValues(alpha: c.isDark ? 0.26 : 0.12);
    final bool isDense = items.length >= 5;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: GlassSurface(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: Material(
            type: MaterialType.transparency,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: SizedBox(
                height: 68,
                child: Row(
                  children: List<Widget>.generate(items.length, (int index) {
                    final bool selected = index == currentIndex;
                    final AppNavItem item = items[index];
                    return Expanded(
                      child: Semantics(
                        button: true,
                        selected: selected,
                        label: item.semanticLabel ?? item.label,
                        child: InkWell(
                          onTap: () => onChanged(index),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOut,
                            margin: EdgeInsets.symmetric(
                              horizontal: isDense ? 3 : 6,
                              vertical: 5,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: isDense ? 3 : 6,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: selected ? activePillColor : null,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Icon(
                                  item.icon,
                                  size: 22,
                                  color:
                                      selected ? activeColor : c.textSecondary,
                                ),
                                const SizedBox(height: 2),
                                Flexible(
                                  child: Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: AppTheme.fontFamily,
                                      fontSize: isDense ? 11 : 11.5,
                                      height: 1.1,
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: selected
                                          ? activeColor
                                          : c.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
