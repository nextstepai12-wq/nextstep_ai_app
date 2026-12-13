import 'package:flutter/material.dart';

import '../theming/app_theme.dart';

class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const <Widget>[],
    this.showBack = true,
    this.onBack,
    this.gradient = true,
    this.bottom,
    this.child,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final bool showBack;
  final VoidCallback? onBack;
  final bool gradient;
  final Widget? bottom;

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final Color fg = gradient ? c.onPrimary : c.textPrimary;
    final Color muted =
        gradient ? c.onPrimary.withValues(alpha: 0.8) : c.textSecondary;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: gradient ? c.primary : c.background,
        border: gradient ? null : Border(bottom: BorderSide(color: c.divider)),
        borderRadius: gradient
            ? const BorderRadius.vertical(
                bottom: Radius.circular(28),
              )
            : null,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  if (showBack)
                    _HeaderGlassBackButton(
                      tooltip: 'رجوع',
                      onPressed: onBack ?? () => Navigator.maybePop(context),
                      onDark: gradient,
                    ),
                  if (showBack) const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.textStyles.headlineSmall?.copyWith(
                            color: fg,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (subtitle != null) ...<Widget>[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.textStyles.bodySmall?.copyWith(
                              color: muted,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  ...actions,
                ],
              ),
              if (child != null) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                child!,
              ],
              if (bottom != null) ...<Widget>[
                const SizedBox(height: AppSpacing.sm),
                bottom!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class AppSliverPageHeader extends StatelessWidget {
  const AppSliverPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const <Widget>[],
    this.showBack = true,
    this.onBack,
    this.expandedHeight = 136,
    this.bottom,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final bool showBack;
  final VoidCallback? onBack;
  final double expandedHeight;
  final PreferredSizeWidget? bottom;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    return SliverAppBar(
      pinned: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: c.primary,
      surfaceTintColor: Colors.transparent,
      foregroundColor: c.onPrimary,
      expandedHeight: expandedHeight,
      leading: showBack
          ? IconButton(
              tooltip: 'رجوع',
              icon: Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.arrow_forward_rounded
                    : Icons.arrow_back_rounded,
                color: c.onPrimary,
              ),
              onPressed: onBack ?? () => Navigator.maybePop(context),
            )
          : null,
      actions: actions,
      bottom: bottom,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: EdgeInsetsDirectional.only(
          start: showBack ? 56 : 20,
          end: actions.isEmpty ? 20 : 56,
          bottom: 14,
        ),
        centerTitle: false,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.titleMedium?.copyWith(
                color: c.onPrimary,
                fontWeight: FontWeight.w800,
                height: 1.25,
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.labelSmall?.copyWith(
                  color: c.onPrimary.withValues(alpha: 0.82),
                  height: 1.25,
                ),
              ),
          ],
        ),
        background: DecoratedBox(
          decoration: BoxDecoration(
            color: c.primary,
          ),
        ),
      ),
    );
  }
}

class _HeaderGlassBackButton extends StatelessWidget {
  const _HeaderGlassBackButton({
    required this.tooltip,
    required this.onPressed,
    required this.onDark,
  });

  final String tooltip;
  final VoidCallback onPressed;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final IconData icon = Directionality.of(context) == TextDirection.rtl
        ? Icons.arrow_forward_rounded
        : Icons.arrow_back_rounded;

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: onDark ? Colors.white.withValues(alpha: 0.14) : c.glassFill,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color:
                  onDark ? Colors.white.withValues(alpha: 0.30) : c.glassBorder,
              width: 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                icon,
                size: 21,
                color: onDark ? Colors.white : c.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
