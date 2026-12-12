import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:nextstep_ai_app/core/helpers/session_helper.dart';
import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_dialogs.dart';
import 'package:nextstep_ai_app/core/widgets/app_drawer.dart';

import '../../logic/training_center_bloc/training_center_bloc.dart';

class TrainingCenterDrawer extends StatelessWidget {
  final VoidCallback? onLogout;

  const TrainingCenterDrawer({super.key, this.onLogout});

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    String currentLocation = '';
    try {
      currentLocation = GoRouterState.of(context).matchedLocation;
    } catch (_) {
      currentLocation = '';
    }

    return AppDrawer(
      width: 300,
      children: <Widget>[
        _buildDrawerHeader(context),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            children: <Widget>[
              const AppDrawerSectionLabel(label: 'القائمة الرئيسية'),
              _drawerItem(
                context,
                icon: Icons.home_rounded,
                title: 'الرئيسية',
                route: '/training-center',
                currentLocation: currentLocation,
              ),
              _drawerItem(
                context,
                icon: Icons.dashboard_rounded,
                title: 'لوحة التحكم',
                route: '/training-center/dashboard',
                currentLocation: currentLocation,
              ),
              _drawerItem(
                context,
                icon: Icons.book_rounded,
                title: 'البرامج التدريبية',
                route: '/training-center/programs',
                currentLocation: currentLocation,
              ),
              _drawerItem(
                context,
                icon: Icons.people_rounded,
                title: 'الطلاب',
                route: '/training-center/students',
                currentLocation: currentLocation,
              ),
              _drawerItem(
                context,
                icon: Icons.person_rounded,
                title: 'المدربون',
                route: '/training-center/instructors',
                currentLocation: currentLocation,
              ),
              _drawerItem(
                context,
                icon: Icons.business_center_rounded,
                title: 'الملف التعريفي',
                route: '/training-center/profile',
                currentLocation: currentLocation,
              ),
              const SizedBox(height: AppSpacing.xs),
              const AppDrawerSectionLabel(label: 'التنبيهات والإعدادات'),
              _drawerItem(
                context,
                icon: Icons.notifications_rounded,
                title: 'الإشعارات',
                route: '/training-center/notifications',
                currentLocation: currentLocation,
                showBadge: true,
              ),
              _drawerItem(
                context,
                icon: Icons.settings_rounded,
                title: 'الإعدادات',
                route: '/training-center/settings',
                currentLocation: currentLocation,
              ),
              _drawerItem(
                context,
                icon: Icons.help_rounded,
                title: 'المساعدة والدعم',
                route: '/training-center/help',
                currentLocation: currentLocation,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            0,
            AppSpacing.sm,
            AppSpacing.xs,
          ),
          child: AppDrawerItem(
            icon: Icons.logout_rounded,
            label: 'تسجيل الخروج',
            destructive: true,
            onTap: () => _showLogoutDialog(context),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
          child: Text(
            'الإصدار 1.0.0',
            textAlign: TextAlign.center,
            style: context.textStyles.labelSmall?.copyWith(color: c.textHint),
          ),
        ),
      ],
    );
  }

  Widget _buildDrawerHeader(BuildContext context) {
    return BlocBuilder<TrainingCenterBloc, TrainingCenterState>(
      builder: (context, state) {
        String centerName = 'مركز التدريب';
        String? logoUrl;
        bool isLoading = false;

        if (state is TrainingCenterLoaded && state.centers.isNotEmpty) {
          final center = state.centers.first;
          centerName = center.name;
          logoUrl = center.logoUrl;
        } else if (state is TrainingCenterLoading) {
          isLoading = true;
        }

        return AppDrawerHeader(
          name: isLoading ? 'جارٍ التحميل...' : centerName,
          subtitle: 'الرياض، المملكة العربية السعودية',
          imageUrl: logoUrl,
          badge: 'بيانات تجريبية',
        );
      },
    );
  }

  Widget _drawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? route,
    String currentLocation = '',
    VoidCallback? onTap,
    bool isLogout = false,
    bool showBadge = false,
  }) {
    final isActive = route != null &&
        !isLogout &&
        (currentLocation == route ||
            (route != '/training-center' &&
                currentLocation.startsWith('$route/')));
    final AppColors c = context.appColors;

    return AppDrawerItem(
      icon: icon,
      label: title,
      selected: isActive,
      destructive: isLogout,
      badgeCount: showBadge ? 1 : 0,
      onTap: onTap ??
          () {
            Navigator.pop(context);
            if (route != null && route != currentLocation) {
              context.pushReplacement(route);
            }
          },
      trailing: isActive
          ? Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: c.primary,
                shape: BoxShape.circle,
              ),
            )
          : null,
    );
  }

  void _showLogoutDialog(BuildContext context) async {
    final bool confirmed = await showAppConfirmDialog(
      context,
      title: 'تسجيل الخروج',
      message: 'هل أنت متأكد من رغبتك في تسجيل الخروج من حساب المركز؟',
      confirmLabel: 'تأكيد الخروج',
      cancelLabel: 'إلغاء',
      destructive: true,
      icon: Icons.logout_rounded,
    );
    if (!confirmed || !context.mounted) return;
    final VoidCallback? externalLogout = onLogout;
    if (externalLogout != null) {
      externalLogout();
    } else {
      await logoutToLogin(context);
    }
  }
}
