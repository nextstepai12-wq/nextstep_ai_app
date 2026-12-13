import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_dialogs.dart';
import 'package:nextstep_ai_app/core/widgets/app_page_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_snack.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';

import '../widgets/training_center_drawer.dart';

class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? c.background : GlassBackground.lightCanvas,
      drawer: const TrainingCenterDrawer(),
      body: GlassBackground(
        showTopCircle: false,
        child: Column(
          children: <Widget>[
          AppPageHeader(
            title: 'التحقق من المركز',
            subtitle: 'متابعة حالة اعتماد المركز',
            showBack: false,
            actions: <Widget>[
              AppIconAction(
                icon: Icons.notifications_outlined,
                tooltip: 'الإشعارات',
                onPressed: () => context.push('/training-center/notifications'),
                background: c.onPrimary.withValues(alpha: 0.16),
                foreground: c.onPrimary,
              ),
              const SizedBox(width: AppSpacing.xs),
              AppIconAction(
                icon: Icons.menu_rounded,
                tooltip: 'القائمة',
                onPressed: () => Scaffold.of(context).openDrawer(),
                background: c.onPrimary.withValues(alpha: 0.16),
                foreground: c.onPrimary,
              ),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: context.pagePadding,
              physics: const BouncingScrollPhysics(),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: AppCard(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        _buildStatusIcon(context),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          'في انتظار التحقق',
                          textAlign: TextAlign.center,
                          style: context.textStyles.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'طلبك قيد المراجعة حالياً',
                          textAlign: TextAlign.center,
                          style: context.textStyles.bodyMedium?.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const AppNoticeCard(
                          message:
                              'نقوم بالتحقق من بيانات المركز لضمان أعلى معايير الجودة.',
                          icon: Icons.verified_user_outlined,
                          tone: AppNoticeTone.info,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              Icons.access_time_rounded,
                              color: c.info,
                              size: 17,
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            Flexible(
                              child: Text(
                                'يستغرق هذا عادةً ٢-٣ أيام عمل',
                                style: context.textStyles.labelLarge?.copyWith(
                                  color: c.info,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        const AppBadge(
                          label: 'الحالة: قيد المراجعة',
                          tone: AppBadgeTone.info,
                          icon: Icons.hourglass_empty_rounded,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        _buildProgressTracker(context),
                        const SizedBox(height: AppSpacing.xl),
                        AppSecondaryButton(
                          label: 'تواصل مع الدعم',
                          icon: Icons.support_agent_rounded,
                          onPressed: _showContactSupportDialog,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('العودة إلى لوحة التحكم'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildStatusIcon(BuildContext context) {
    final AppColors c = context.appColors;
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: c.infoSoft,
            shape: BoxShape.circle,
            border: Border.all(color: c.info.withValues(alpha: 0.25)),
          ),
          child: Icon(
            Icons.pending_actions_rounded,
            color: c.info,
            size: 40,
          ),
        ),
        PositionedDirectional(
          top: 0,
          end: 0,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: c.surface,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: ScaleTransition(
                scale: _pulseAnimation,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: c.warning,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressTracker(BuildContext context) {
    final AppColors c = context.appColors;
    final steps = <Map<String, dynamic>>[
      <String, dynamic>{'label': 'بيانات الحساب', 'completed': true},
      <String, dynamic>{'label': 'بيانات المركز', 'completed': true},
      <String, dynamic>{
        'label': 'التحقق',
        'completed': false,
        'current': true,
      },
      <String, dynamic>{'label': 'اكتمال', 'completed': false},
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          children: <Widget>[
            Stack(
              alignment: AlignmentDirectional.centerStart,
              children: <Widget>[
                Container(
                  height: 2,
                  width: double.infinity,
                  color: c.divider,
                ),
                FractionallySizedBox(
                  widthFactor: 0.66,
                  child: Container(height: 2, color: c.primary),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: steps.map((step) {
                    final isCompleted = step['completed'] as bool;
                    final isCurrent = step['current'] as bool? ?? false;

                    return Column(
                      children: <Widget>[
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? c.primary
                                : isCurrent
                                    ? c.surface
                                    : c.surfaceAlt,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isCompleted
                                  ? c.primary
                                  : isCurrent
                                      ? c.primary
                                      : c.divider,
                              width: isCurrent ? 2 : 1,
                            ),
                          ),
                          child: isCompleted
                              ? Icon(
                                  Icons.check_rounded,
                                  color: c.onPrimary,
                                  size: 18,
                                )
                              : isCurrent
                                  ? ScaleTransition(
                                      scale: _pulseAnimation,
                                      child: Icon(
                                        Icons.more_horiz_rounded,
                                        color: c.primary,
                                        size: 20,
                                      ),
                                    )
                                  : Icon(
                                      Icons.flag_rounded,
                                      color: c.textHint,
                                      size: 18,
                                    ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        SizedBox(
                          width: 74,
                          child: Text(
                            step['label'] as String,
                            textAlign: TextAlign.center,
                            style: context.textStyles.labelSmall?.copyWith(
                              fontWeight:
                                  isCurrent ? FontWeight.w700 : FontWeight.w400,
                              color: isCurrent
                                  ? c.primary
                                  : isCompleted
                                      ? c.textSecondary
                                      : c.textHint,
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _showContactSupportDialog() {
    final AppColors c = context.appColors;
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const AppSheetHeader(
                  title: 'تواصل مع الدعم',
                  subtitle: 'فريق الدعم متاح لمساعدتك في أي استفسار',
                  icon: Icons.support_agent_rounded,
                ),
                AppSheetOption(
                  icon: Icons.chat_rounded,
                  title: 'الدردشة المباشرة',
                  subtitle: 'تواصل فوري مع فريق الدعم',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    AppSnack.info(
                      context,
                      'الدردشة المباشرة غير متاحة في هذه النسخة',
                    );
                  },
                ),
                AppSheetOption(
                  icon: Icons.email_rounded,
                  title: 'البريد الإلكتروني',
                  subtitle: 'support@nextstep.ai',
                  color: c.success,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    AppSnack.info(
                      context,
                      'البريد الإلكتروني غير متاح في هذه النسخة',
                    );
                  },
                ),
                AppSheetOption(
                  icon: Icons.phone_rounded,
                  title: 'اتصال هاتفي',
                  subtitle: '+966 50 123 4567',
                  color: c.warning,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    AppSnack.info(
                      context,
                      'الاتصال الهاتفي غير متاح في هذه النسخة',
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                AppSecondaryButton(
                  label: 'إلغاء',
                  onPressed: () => Navigator.pop(sheetContext),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
