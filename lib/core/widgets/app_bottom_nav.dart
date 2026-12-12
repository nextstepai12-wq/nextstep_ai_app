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
    final Color unselectedColor =
        c.isDark ? c.textSecondary : const Color(0xFF334155);
    final bool isDense = items.length >= 5;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          18,
        ),
        child: GlassSurface(
          grouped: false,
          blurSigma: 28,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          child: Material(
            type: MaterialType.transparency,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 66),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    children: List<Widget>.generate(items.length, (int index) {
                      final bool selected = index == currentIndex;
                      final AppNavItem item = items[index];
                      final Color fgColor =
                          selected ? c.onPrimary : unselectedColor;

                      return Expanded(
                        child: Semantics(
                          button: true,
                          selected: selected,
                          label: item.semanticLabel ?? item.label,
                          child: InkWell(
                            onTap: () => onChanged(index),
                            borderRadius: BorderRadius.circular(AppRadius.lg),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOut,
                              height: 52,
                              margin: EdgeInsets.symmetric(
                                horizontal: isDense ? 1.5 : 2,
                                vertical: 7,
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: isDense ? 2 : 4,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: selected ? c.primary : null,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.lg),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: <Widget>[
                                  Icon(
                                    item.icon,
                                    size: isDense ? 19 : 20,
                                    color: fgColor,
                                  ),
                                  const SizedBox(height: 2),
                                  Flexible(
                                    child: Text(
                                      item.label,
                                      maxLines: 1,
                                      softWrap: false,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: AppTheme.fontFamily,
                                        fontSize: isDense ? 10.5 : 11.5,
                                        height: 1.1,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: fgColor,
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
      ),
    );
  }
}
