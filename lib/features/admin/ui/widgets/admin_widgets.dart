import 'package:flutter/material.dart';

import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_dialogs.dart';
import 'package:nextstep_ai_app/core/widgets/glass_surface.dart';

class AdminStatCard extends StatelessWidget {
  const AdminStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.helper,
    this.tone,
    this.soft,
    this.onTap,
    this.trailing,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? helper;
  final Color? tone;
  final Color? soft;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final Color fg = tone ?? c.primary;
    final Color bg = soft ?? c.primarySoft;

    return AppCard(
      onTap: onTap,
      semanticLabel: '$label: $value',
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, size: 19, color: fg),
              ),
              const Spacer(),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.headlineSmall?.copyWith(
              color: c.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.labelMedium?.copyWith(
              color: c.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (helper != null) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              helper!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.labelSmall?.copyWith(
                color: c.textHint,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class AdminFilterChips extends StatelessWidget {
  const AdminFilterChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.scrollable = true,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;

    final List<Widget> chips = options.map((String option) {
      final bool isSelected = option == selected;
      return ChoiceChip(
        label: Text(option),
        selected: isSelected,
        onSelected: (_) => onSelected(option),
        showCheckmark: false,
        selectedColor: c.primarySoft,
        backgroundColor: c.glassFill,
        side: BorderSide(color: isSelected ? c.primary : c.glassBorder),
        labelStyle: context.textStyles.labelMedium?.copyWith(
          color: isSelected ? c.primaryText : c.textSecondary,
          fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
        ),
      );
    }).toList();

    if (!scrollable) {
      return Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: chips,
      );
    }

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (_, int index) => chips[index],
      ),
    );
  }
}

class AdminToolbar extends StatelessWidget {
  const AdminToolbar({
    super.key,
    required this.child,
    this.filters,
    this.trailing,
  });

  final Widget child;
  final Widget? filters;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AdminContentWidth(
      padding: EdgeInsets.fromLTRB(
        context.pagePadding.horizontal / 2,
        AppSpacing.md,
        context.pagePadding.horizontal / 2,
        AppSpacing.xxs,
      ),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(child: child),
                if (trailing != null) ...<Widget>[
                  const SizedBox(width: AppSpacing.xs),
                  trailing!,
                ],
              ],
            ),
            if (filters != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              filters!,
            ],
          ],
        ),
      ),
    );
  }
}

class AdminInfoRow extends StatelessWidget {
  const AdminInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
  });

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 16, color: c.textHint),
            const SizedBox(width: AppSpacing.xs),
          ],
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: context.textStyles.labelMedium?.copyWith(
                color: c.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              value,
              style: context.textStyles.bodyMedium?.copyWith(
                color: c.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminDetailSheet extends StatelessWidget {
  const AdminDetailSheet({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.children,
    this.actions = const <Widget>[],
    this.headerTrailing,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final List<Widget> children;
  final List<Widget> actions;
  final Widget? headerTrailing;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      grouped: false,
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadius.xl),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  0,
                ),
                child: AppSheetHeader(
                  title: title,
                  subtitle: subtitle,
                  icon: icon,
                  trailing: headerTrailing,
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      ...children,
                      if (actions.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.lg),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          alignment: WrapAlignment.end,
                          children: actions,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminStatusBadge extends StatelessWidget {
  const AdminStatusBadge({
    super.key,
    required this.status,
    this.activeLabel = 'نشط',
    this.pendingLabel = 'قيد الانتظار',
    this.inactiveLabel = 'غير نشط',
  });

  final String status;
  final String activeLabel;
  final String pendingLabel;
  final String inactiveLabel;

  @override
  Widget build(BuildContext context) {
    final String normalized = status.toLowerCase();
    final bool active = normalized == 'active' || status == 'نشط';
    final bool pending = normalized == 'pending' || status == 'قيد الانتظار';

    final AppBadgeTone tone = active
        ? AppBadgeTone.success
        : pending
            ? AppBadgeTone.warning
            : AppBadgeTone.danger;
    final String label = active
        ? activeLabel
        : pending
            ? pendingLabel
            : inactiveLabel;

    return AppBadge(label: label, tone: tone, showDot: true, dense: true);
  }
}

class AdminListItemCard extends StatelessWidget {
  const AdminListItemCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tone,
    required this.soft,
    this.description,
    this.badges = const <Widget>[],
    this.meta = const <Widget>[],
    this.onTap,
    this.trailing,
    this.highlighted = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color tone;
  final Color soft;
  final String? description;
  final List<Widget> badges;
  final List<Widget> meta;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    return AppCard(
      onTap: onTap,
      semanticLabel: title,
      borderColor: highlighted ? c.primary : null,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: soft,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, size: 21, color: tone),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.titleSmall?.copyWith(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.bodySmall?.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...<Widget>[
                const SizedBox(width: AppSpacing.xs),
                trailing!,
              ],
            ],
          ),
          if (badges.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: badges,
            ),
          ],
          if (description != null && description!.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              description!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.bodySmall?.copyWith(
                color: c.textSecondary,
                height: 1.55,
              ),
            ),
          ],
          if (meta.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: meta,
            ),
          ],
        ],
      ),
    );
  }
}

class AdminMetaText extends StatelessWidget {
  const AdminMetaText({super.key, required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 13, color: c.textHint),
        const SizedBox(width: 4),
        Text(
          label,
          style: context.textStyles.labelSmall?.copyWith(
            color: c.textSecondary,
          ),
        ),
      ],
    );
  }
}

class AdminContentWidth extends StatelessWidget {
  const AdminContentWidth({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.md),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppLayout.maxContentWidth,
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
