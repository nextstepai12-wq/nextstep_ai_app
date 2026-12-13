import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_page_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_responsive.dart';
import 'package:nextstep_ai_app/core/widgets/app_section_header.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';

import '../../logic/training_center_bloc/training_center_bloc.dart';
import '../../logic/training_programs_bloc/training_programs_bloc.dart';
import '../widgets/training_center_drawer.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isDataLoaded = false;
  bool _isRefreshing = false;
  bool _isMonthly = true;

  final Map<String, dynamic> _mockStats = {
    'totalStudents': 3240,
    'studentsTrend': '12%',
    'activeCourses': 24,
    'newCourses': '3 جديدة',
    'revenue': '45,800',
    'revenueTrend': '8%',
    'newApplications': 5,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isDataLoaded) {
        context.read<TrainingCenterBloc>().add(const LoadTrainingCenters());
        context.read<TrainingProgramsBloc>().add(const LoadTrainingPrograms());
        _isDataLoaded = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: isDark ? c.background : GlassBackground.lightCanvas,
      drawer: const TrainingCenterDrawer(),
      body: GlassBackground(
        showTopCircle: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: <Widget>[
          AppSliverPageHeader(
            title: 'لوحة التحكم',
            subtitle: 'نظرة عامة على أداء المركز',
            showBack: false,
            actions: <Widget>[
              Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
                child: AppIconAction(
                  icon: Icons.menu_rounded,
                  tooltip: 'القائمة',
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  background: c.onPrimary.withValues(alpha: 0.14),
                  foreground: c.onPrimary,
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: AppPageBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _buildStatusBanner(context),
                  const SizedBox(height: AppSpacing.sm),
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: SampleDataBadge(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildKpiGrid(context),
                  const SizedBox(height: AppSpacing.md),
                  _buildRevenueChartCard(context),
                  const SizedBox(height: AppSpacing.md),
                  _buildEnrollmentChartCard(context),
                  const SizedBox(height: AppSpacing.md),
                  _buildTopCoursesCard(context),
                  const SizedBox(height: AppSpacing.md),
                  _buildUpcomingActivitiesCard(context),
                  const SizedBox(height: AppSpacing.md),
                  _buildRecentReviewsCard(context),
                ],
              ),
            ),
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildStatusBanner(BuildContext context) {
    final AppColors c = context.appColors;
    return BlocBuilder<TrainingCenterBloc, TrainingCenterState>(
      builder: (context, state) {
        String centerName = 'مركز التدريب';
        if (state is TrainingCenterLoaded && state.centers.isNotEmpty) {
          centerName = state.centers.first.name;
        }

        return AppCard(
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.success,
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: c.success.withValues(alpha: 0.35),
                          blurRadius: 6,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'نظرة عامة على أداء $centerName',
                      style: context.textStyles.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  const AppBadge(label: 'بيانات تجريبية', showDot: true),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: <Widget>[
                  _buildDateFilterChip(context),
                  const Spacer(),
                  IconButton(
                    tooltip: 'تحديث البيانات',
                    onPressed: _isRefreshing ? null : _refresh,
                    style: IconButton.styleFrom(
                      backgroundColor: c.surfaceAlt,
                      foregroundColor: c.primary,
                      minimumSize: const Size(44, 44),
                    ),
                    icon: _isRefreshing
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: c.primary,
                            ),
                          )
                        : const Icon(Icons.refresh_rounded, size: 20),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDateFilterChip(BuildContext context) {
    final AppColors c = context.appColors;
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: c.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.calendar_today_rounded, size: 15, color: c.primary),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            'آخر 30 يوم',
            style: context.textStyles.labelMedium?.copyWith(
              color: c.primary,
            ),
          ),
          const SizedBox(width: 2),
          Icon(Icons.keyboard_arrow_down_rounded, size: 15, color: c.primary),
        ],
      ),
    );
  }

  Future<void> _refresh() async {
    setState(() => _isRefreshing = true);
    context.read<TrainingCenterBloc>().add(const LoadTrainingCenters());
    context.read<TrainingProgramsBloc>().add(const LoadTrainingPrograms());
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted) setState(() => _isRefreshing = false);
  }

  Widget _buildKpiGrid(BuildContext context) {
    final stats = _mockStats;
    return AppAdaptiveGrid(
      minItemWidth: 160,
      maxColumns: 4,
      children: <Widget>[
        _buildKpiCard(
          context,
          icon: Icons.group_rounded,
          value: _formatNumber(stats['totalStudents'] as int),
          label: 'إجمالي الطلاب',
          badge: '+${stats['studentsTrend']}',
          badgeColor: context.appColors.success,
        ),
        _buildKpiCard(
          context,
          icon: Icons.payments_rounded,
          value: '${stats['revenue']}',
          unit: 'ر.س',
          label: 'الإيرادات المحصلة',
          badge: '+${stats['revenueTrend']}',
          badgeColor: context.appColors.success,
        ),
        _buildKpiCard(
          context,
          icon: Icons.menu_book_rounded,
          value: '${stats['activeCourses']}',
          label: 'الدورات النشطة',
          badge: '+${stats['newCourses']}',
          badgeColor: context.appColors.success,
        ),
        _buildNewApplicationsCard(context),
      ],
    );
  }

  String _formatNumber(int number) {
    final string = number.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < string.length; i++) {
      final position = string.length - i;
      buffer.write(string[i]);
      if (position > 1 && position % 3 == 1) buffer.write(',');
    }
    return buffer.toString();
  }

  Widget _buildKpiCard(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    String? unit,
    required String badge,
    required Color badgeColor,
  }) {
    final AppColors c = context.appColors;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.primarySoft,
                ),
                child: Icon(icon, size: 19, color: c.primary),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.arrow_upward_rounded,
                      size: 12,
                      color: badgeColor,
                    ),
                    Flexible(
                      child: Text(
                        badge,
                        style: context.textStyles.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: badgeColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Flexible(
                child: Text(
                  value,
                  style: context.textStyles.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (unit != null) ...<Widget>[
                const SizedBox(width: AppSpacing.xxs),
                Text(unit, style: context.textStyles.labelSmall),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: context.textStyles.bodySmall?.copyWith(
              color: c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewApplicationsCard(BuildContext context) {
    final AppColors c = context.appColors;
    return AppCard(
      onTap: () => context.push('/training-center/students'),
      semanticLabel: 'عرض طلبات التسجيل الجديدة',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.warningSoft,
                ),
                child: Icon(
                  Icons.assignment_rounded,
                  size: 19,
                  color: c.warning,
                ),
              ),
              const Spacer(),
              const AppBadge(label: 'مطلوبة الآن', tone: AppBadgeTone.danger),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${_mockStats['newApplications']}',
                      style: context.textStyles.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'طلبات جديدة',
                      style: context.textStyles.bodySmall?.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.surfaceAlt,
                ),
                child: Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.arrow_back_rounded
                      : Icons.arrow_forward_rounded,
                  size: 17,
                  color: c.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueChartCard(BuildContext context) {
    const monthly = <(String, String, double)>[
      ('يناير', '28k', 60.0),
      ('فبراير', '32k', 72.0),
      ('مارس', '35k', 82.0),
      ('أبريل', '41k', 98.0),
      ('مايو', '39k', 92.0),
      ('يونيو', '45.8k', 114.0),
    ];
    const yearly = <(String, String, double)>[
      ('2021', '180k', 70.0),
      ('2022', '230k', 84.0),
      ('2023', '290k', 96.0),
      ('2024', '350k', 108.0),
      ('2025', '420k', 118.0),
      ('2026', '45.8k', 122.0),
    ];
    final data = _isMonthly ? monthly : yearly;
    final AppColors c = context.appColors;

    return AppCard(
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.bar_chart_rounded, size: 19, color: c.primary),
              const SizedBox(width: AppSpacing.xxs),
              Expanded(
                child: Text(
                  'الإيرادات الشهرية',
                  style: context.textStyles.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: c.surfaceAlt,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    _buildChartToggle(
                      context,
                      'شهر',
                      _isMonthly,
                      () => setState(() => _isMonthly = true),
                    ),
                    _buildChartToggle(
                      context,
                      'سنة',
                      !_isMonthly,
                      () => setState(() => _isMonthly = false),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (final (index, item) in data.indexed) ...<Widget>[
                  if (index > 0) const SizedBox(width: AppSpacing.xxs),
                  Expanded(
                    child: _buildBarColumn(
                      context,
                      item.$2,
                      item.$3,
                      index == data.length - 1,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Divider(color: c.divider),
          const SizedBox(height: AppSpacing.xxs),
          Row(
            children: <Widget>[
              for (final (index, item) in data.indexed) ...<Widget>[
                if (index > 0) const SizedBox(width: AppSpacing.xxs),
                Expanded(
                  child: Text(
                    item.$1,
                    textAlign: TextAlign.center,
                    style: context.textStyles.labelSmall?.copyWith(
                      fontWeight: index == data.length - 1
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: index == data.length - 1
                          ? c.primary
                          : c.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartToggle(
    BuildContext context,
    String label,
    bool selected,
    VoidCallback onTap,
  ) {
    final AppColors c = context.appColors;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(minHeight: 36, minWidth: 44),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xxs,
          ),
          decoration: BoxDecoration(
            color: selected ? c.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: context.textStyles.labelMedium?.copyWith(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? c.onPrimary : c.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBarColumn(
    BuildContext context,
    String value,
    double height,
    bool isCurrent,
  ) {
    final AppColors c = context.appColors;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: <Widget>[
        Text(
          value,
          style: context.textStyles.labelSmall?.copyWith(
            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
            color: isCurrent ? c.primary : c.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
          width: 22,
          height: height,
          decoration: BoxDecoration(
            color: isCurrent ? c.primary : c.primary.withValues(alpha: 0.55),
            borderRadius: const BorderRadiusDirectional.vertical(
              top: Radius.circular(AppRadius.xs),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEnrollmentChartCard(BuildContext context) {
    final AppColors c = context.appColors;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'حركة التسجيلات',
                      style: context.textStyles.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'الكورسات الأكاديمية مقابل التدريب الميداني',
                      style: context.textStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(Icons.show_chart_rounded, size: 19, color: c.textHint),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.xxs,
            children: <Widget>[
              _buildLegendDot(context, c.primary, 'الدورات الأكاديمية'),
              _buildLegendDot(context, c.warning, 'التدريب الميداني'),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            height: 120,
            width: double.infinity,
            child: CustomPaint(
              size: Size.infinite,
              painter: _SplineChartPainter(
                academicColor: c.primary,
                fieldColor: c.warning,
                gridColor: c.divider,
                surfaceColor: c.surface,
                academicPoints: const <Offset>[
                  Offset(0, 95),
                  Offset(110, 60),
                  Offset(220, 38),
                  Offset(320, 18),
                ],
                fieldPoints: const <Offset>[
                  Offset(0, 105),
                  Offset(120, 80),
                  Offset(230, 55),
                  Offset(320, 40),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              for (final String label in <String>[
                'الأسبوع 1',
                'الأسبوع 2',
                'الأسبوع 3',
                'الأسبوع 4',
              ])
                Text(label, style: context.textStyles.labelSmall),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDot(BuildContext context, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: AppSpacing.xxs),
        Text(label, style: context.textStyles.labelSmall),
      ],
    );
  }

  Widget _buildTopCoursesCard(BuildContext context) {
    const courses = <(String, double, String, bool)>[
      ('دورة إدارة المشاريع الاحترافية ®PMP', 0.95, '480 طالب مسجل', true),
      ('دورة أمن المعلومات والسيبراني', 0.78, '350 طالب مسجل', false),
      ('تدريب ميداني: صيانة أنظمة HVAC', 0.65, '210 طالب مسجل', false),
    ];
    final AppColors c = context.appColors;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppSectionHeader(
            title: 'أفضل الدورات أداءً',
            icon: Icons.workspace_premium_rounded,
            actionLabel: 'عرض الكل',
            onAction: () => context.push('/training-center/programs'),
          ),
          const SizedBox(height: AppSpacing.sm),
          ...courses.map((course) {
            final (title, progress, students, isTop) = course;
            return Container(
              margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.xs),
              decoration: BoxDecoration(
                color: c.surfaceAlt,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: c.primarySoft,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(
                      Icons.school_rounded,
                      size: 22,
                      color: c.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                title,
                                style: context.textStyles.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            Text(
                              '${(progress * 100).round()}%',
                              style: context.textStyles.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: isTop ? c.warning : c.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 5,
                            backgroundColor: c.divider,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isTop ? c.warning : c.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          students,
                          style: context.textStyles.bodySmall?.copyWith(
                            color: c.textHint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildUpcomingActivitiesCard(BuildContext context) {
    final AppColors c = context.appColors;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'الأنشطة القادمة',
                  style: context.textStyles.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const AppBadge(label: '3', tone: AppBadgeTone.danger),
              const SizedBox(width: AppSpacing.xxs),
              Icon(Icons.event_note_rounded, size: 19, color: c.textHint),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          _buildActivityTile(
            context,
            day: '15',
            month: 'يونيو',
            title: 'بدء دورة إدارة المشاريع الاحترافية',
            icon: Icons.location_on_rounded,
            subtitle: 'الرياض • القاعة الرئيسية',
          ),
          _buildActivityTile(
            context,
            day: '20',
            month: 'يونيو',
            title: 'تدريب ميداني: ورشة السلامة المهنية',
            icon: Icons.build_rounded,
            subtitle: 'الدمام • موقع التدريب الميداني',
          ),
          _buildActivityTile(
            context,
            day: '25',
            month: 'يونيو',
            title: 'انتهاء التسجيل: دورة Excel المتقدم',
            icon: Icons.timer_rounded,
            subtitle: 'اقتراب إغلاق باب التسجيل (متبقي مقعدين)',
            accent: c.warning,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityTile(
    BuildContext context, {
    required String day,
    required String month,
    required String title,
    required IconData icon,
    required String subtitle,
    Color? accent,
  }) {
    final AppColors c = context.appColors;
    final Color tone = accent ?? c.primary;
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.xxs),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.xxs,
        vertical: AppSpacing.xxs,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: tone.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  day,
                  style: context.textStyles.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: tone,
                  ),
                ),
                Text(
                  month,
                  style: context.textStyles.labelSmall?.copyWith(color: tone),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: context.textStyles.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: <Widget>[
                    Icon(icon, size: 13, color: tone),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        subtitle,
                        style: context.textStyles.bodySmall?.copyWith(
                          color: tone,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xxs),
          Icon(
            Directionality.of(context) == TextDirection.rtl
                ? Icons.arrow_back_ios_rounded
                : Icons.arrow_forward_ios_rounded,
            size: 14,
            color: c.textHint,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentReviewsCard(BuildContext context) {
    const reviews = <(String, String, IconData)>[
      (
        'عبدالله الشمري',
        'محتوى احترافي جداً والمدرب متمكن ومتابع لكل التفاصيل خطوة بخطوة. أنصح بالالتحاق بشدة!',
        Icons.person_rounded,
      ),
      (
        'فيصل الخالدي',
        'تنظيم ممتاز وبيئة تدريب عملية تفوق التوقعات، التطبيق الميداني أعطى قيمة حقيقية للشهادة.',
        Icons.person_rounded,
      ),
    ];
    final AppColors c = context.appColors;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.star_rounded, size: 19, color: c.warning),
              const SizedBox(width: AppSpacing.xxs),
              Expanded(
                child: Text(
                  'آخر التقييمات',
                  style: context.textStyles.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text('عرض تجريبي', style: context.textStyles.labelSmall),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ...reviews.map((review) {
            final (name, text, icon) = review;
            return Container(
              margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: c.surfaceAlt,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: c.primarySoft,
                    foregroundColor: c.primary,
                    child: Icon(icon, size: 18),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                name,
                                style: context.textStyles.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List<Widget>.generate(
                                5,
                                (_) => Icon(
                                  Icons.star_rounded,
                                  size: 13,
                                  color: c.warning,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          text,
                          style: context.textStyles.bodySmall?.copyWith(
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _SplineChartPainter extends CustomPainter {
  const _SplineChartPainter({
    required this.academicPoints,
    required this.fieldPoints,
    required this.academicColor,
    required this.fieldColor,
    required this.gridColor,
    required this.surfaceColor,
  });

  final List<Offset> academicPoints;
  final List<Offset> fieldPoints;
  final Color academicColor;
  final Color fieldColor;
  final Color gridColor;
  final Color surfaceColor;

  @override
  void paint(Canvas canvas, Size size) {
    const designWidth = 320.0;
    const designHeight = 120.0;
    final scaleX = size.width / designWidth;
    final scaleY = size.height / designHeight;

    Offset map(Offset p) => Offset(p.dx * scaleX, p.dy * scaleY);

    void drawSparkline({
      required List<Offset> rawPoints,
      required Color lineColor,
      required Color fillColorTop,
      required List<int> highlightIndices,
    }) {
      final points = rawPoints.map(map).toList();
      final curved = _createSmoothPath(points);

      final fillPath = Path.from(curved)
        ..lineTo(points.last.dx, size.height)
        ..lineTo(points.first.dx, size.height)
        ..close();
      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: AlignmentDirectional.topCenter,
          end: AlignmentDirectional.bottomCenter,
          colors: <Color>[fillColorTop, fillColorTop.withValues(alpha: 0)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      canvas.drawPath(fillPath, fillPaint);

      canvas.drawPath(
        curved,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );

      for (final index in highlightIndices) {
        final isLast = index == points.length - 1;
        if (isLast) {
          canvas.drawCircle(points[index], 3.6, Paint()..color = lineColor);
        } else {
          canvas.drawCircle(
            points[index],
            3.2,
            Paint()
              ..color = surfaceColor
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.8,
          );
          canvas.drawCircle(
            points[index],
            4.5,
            Paint()
              ..color = lineColor
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.8,
          );
        }
      }
    }

    final gridPaint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    for (final fraction in <double>[20 / 120, 65 / 120, 110 / 120]) {
      final y = size.height * fraction;
      _drawDashedLine(canvas, Offset(0, y), Offset(size.width, y), gridPaint);
    }

    drawSparkline(
      rawPoints: fieldPoints,
      lineColor: fieldColor,
      fillColorTop: fieldColor.withValues(alpha: 0.30),
      highlightIndices: const <int>[1, 2, 3],
    );
    drawSparkline(
      rawPoints: academicPoints,
      lineColor: academicColor,
      fillColorTop: academicColor.withValues(alpha: 0.25),
      highlightIndices: const <int>[1, 2, 3],
    );
  }

  Path _createSmoothPath(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      final midX = (p0.dx + p1.dx) / 2;
      path.cubicTo(midX, p0.dy, midX, p1.dy, p1.dx, p1.dy);
    }
    return path;
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashWidth = 5.0;
    const dashSpace = 4.0;
    final distance = (end - start).distance;
    final dx = (end.dx - start.dx) / distance;
    final dy = (end.dy - start.dy) / distance;
    var drawn = 0.0;
    while (drawn < distance) {
      final segment = (drawn + dashWidth).clamp(0, distance) as double;
      canvas.drawLine(
        start + Offset(dx * drawn, dy * drawn),
        start + Offset(dx * segment, dy * segment),
        paint,
      );
      drawn += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _SplineChartPainter oldDelegate) =>
      oldDelegate.academicPoints != academicPoints ||
      oldDelegate.fieldPoints != fieldPoints ||
      oldDelegate.academicColor != academicColor ||
      oldDelegate.fieldColor != fieldColor ||
      oldDelegate.gridColor != gridColor ||
      oldDelegate.surfaceColor != surfaceColor;
}
