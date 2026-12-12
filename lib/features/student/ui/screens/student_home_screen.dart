import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nextstep_ai_app/core/helpers/hive_storage.dart';
import 'package:nextstep_ai_app/core/helpers/token_manager.dart';
import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_responsive.dart';
import 'package:nextstep_ai_app/core/widgets/app_section_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_states.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';
import 'package:nextstep_ai_app/core/widgets/glass_card.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/student_main_screen.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen>
    with TickerProviderStateMixin {
  String _userName = 'طالب';
  Map<String, dynamic>? _profileData;
  bool _isLoading = true;
  String? _errorMessage;
  int _answeredQuestions = 0;
  final int _totalQuestions = 6;
  int _assessmentPercent = 0;
  bool _assessmentCompleted = false;

  late AnimationController _staggerController;
  late List<Animation<double>> _fadeAnimations;
  late List<Animation<Offset>> _slideAnimations;

  static const int _itemCount = 7;

  @override
  void initState() {
    super.initState();
    _initStaggeredAnimations();
    _loadUserData();
  }

  void _initStaggeredAnimations() {
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnimations = [];
    _slideAnimations = [];
    for (int i = 0; i < _itemCount; i++) {
      final start = (i * 0.08).clamp(0.0, 1.0);
      final end = (start + 0.4).clamp(0.0, 1.0);
      _fadeAnimations.add(
        Tween<double>(begin: 0, end: 1).animate(
          CurvedAnimation(
            parent: _staggerController,
            curve: Interval(start, end, curve: Curves.easeOut),
          ),
        ),
      );
      _slideAnimations.add(
        Tween<Offset>(
          begin: const Offset(0, 0.15),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(
            parent: _staggerController,
            curve: Interval(start, end, curve: Curves.easeOutCubic),
          ),
        ),
      );
    }
    _staggerController.forward();
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  void _changeTab(int index) {
    StudentMainScreen.tabNotifier.value = index;
  }

  double _navClearance(BuildContext context) {
    final double navMinHeight =
        68 + AppSpacing.sm + MediaQuery.viewPaddingOf(context).bottom;
    final double bottomInset =
        math.max(MediaQuery.paddingOf(context).bottom, navMinHeight);
    return bottomInset + AppSpacing.sm;
  }

  double _contentBottomPadding(BuildContext context) {
    return _navClearance(context) + 68;
  }

  Future<void> _loadUserData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final cachedData = await TokenManager.getUserData();
      final savedAnswers =
          await HiveStorage.getData('assessment_cache', 'answers');
      final completed =
          await HiveStorage.getData('assessment_cache', 'completed');
      final answerCount = savedAnswers is Map ? savedAnswers.length : 0;
      final answered = answerCount.clamp(0, _totalQuestions).toInt();
      if (mounted) {
        setState(() {
          _userName = cachedData['name'] ?? 'طالب';
          _profileData = <String, dynamic>{};
          _answeredQuestions = answered;
          _assessmentPercent = ((answered / _totalQuestions) * 100).round();
          _assessmentCompleted =
              completed == true || answered >= _totalQuestions;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorMessage = 'تعذّر تحميل البيانات');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: c.background,
        extendBodyBehindAppBar: true,
        body: _isLoading
            ? _buildSkeleton(c)
            : _errorMessage != null
                ? _buildErrorState(c)
                : _buildContent(c),
      ),
    );
  }

  Widget _buildSkeleton(AppColors c) {
    return GlassBackground(
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _buildShimmerHeader(c),
            Expanded(
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.md,
                  AppSpacing.xs,
                  AppSpacing.md,
                  _contentBottomPadding(context),
                ),
                child: Column(
                  children: List.generate(
                    5,
                    (_) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: _shimmerBox(c, height: 84, radius: AppRadius.xl),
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

  Widget _shimmerBox(
    AppColors c, {
    double height = 80,
    double radius = AppRadius.xl,
  }) {
    return GlassCard(
      padding: EdgeInsets.zero,
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        width: double.infinity,
      ),
    );
  }

  Widget _buildShimmerHeader(AppColors c) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        0,
      ),
      child: GlassCard(
        padding: EdgeInsets.zero,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: const SizedBox(
          height: 140,
          width: double.infinity,
        ),
      ),
    );
  }

  Widget _buildErrorState(AppColors c) {
    return GlassBackground(
      child: SafeArea(
        child: AppErrorState(message: _errorMessage!, onRetry: _loadUserData),
      ),
    );
  }

  Widget _buildContent(AppColors c) {
    return GlassBackground(
      child: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.md,
                      AppSpacing.xs,
                      AppSpacing.md,
                      _contentBottomPadding(context),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _animatedItem(0, _buildAppBar(c)),
                        const SizedBox(height: AppSpacing.sm),
                        _animatedItem(1, _buildWelcomeSection(c)),
                        const SizedBox(height: AppSpacing.md),
                        _animatedItem(2, _buildSearchBar(c)),
                        const SizedBox(height: AppSpacing.md),
                        _animatedItem(3, _buildProgressCard(c)),
                        const SizedBox(height: AppSpacing.md),
                        _animatedItem(4, _buildStatsSection(c)),
                        const SizedBox(height: AppSpacing.xl),
                        _animatedItem(5, _buildQuickServices(c)),
                        const SizedBox(height: AppSpacing.xl),
                        _animatedItem(6, _buildRecommendations(c)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          PositionedDirectional(
            start: AppSpacing.md,
            bottom: _navClearance(context),
            child: _buildFAB(c),
          ),
        ],
      ),
    );
  }

  Widget _animatedItem(int index, Widget child) {
    if (MediaQuery.of(context).disableAnimations) return child;
    if (index >= _fadeAnimations.length) return child;
    return FadeTransition(
      opacity: _fadeAnimations[index],
      child: SlideTransition(
        position: _slideAnimations[index],
        child: child,
      ),
    );
  }

  Widget _buildAppBar(AppColors c) {
    return Row(
      children: [
        _glassIconAction(
          c: c,
          icon: Icons.menu_rounded,
          tooltip: 'القائمة',
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
        const SizedBox(width: AppSpacing.xs),
        _glassIconAction(
          c: c,
          icon: Icons.notifications_outlined,
          tooltip: 'الإشعارات',
          badgeCount: 3,
          onPressed: () => context.push('/student/notifications'),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 14,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: c.primary,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            boxShadow: AppShadows.glass(c),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.school_rounded, color: c.onPrimary, size: 18),
              const SizedBox(width: 6),
              Text(
                'NextStep AI',
                style: TextStyle(
                  color: c.onPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _glassIconAction({
    required AppColors c,
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
    int badgeCount = 0,
  }) {
    return Tooltip(
      message: tooltip,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          GlassCard(
            onTap: onPressed,
            semanticLabel: tooltip,
            padding: EdgeInsets.zero,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Icon(icon, color: c.primaryText, size: 22),
            ),
          ),
          if (badgeCount > 0)
            PositionedDirectional(
              top: -4,
              end: -4,
              child: IgnorePointer(
                child: AppCountBadge(count: badgeCount, max: 9),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWelcomeSection(AppColors c) {
    final studentType =
        _profileData?['student_type'] == 'university' ? 'طالب جامعي' : 'طالب';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'مرحباً بك',
                        style: TextStyle(
                          fontSize: 14,
                          color: c.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.waving_hand_rounded,
                        size: 18,
                        color: c.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          _userName,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: c.textPrimary,
                            letterSpacing: -0.3,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppBadge(
                        label: studentType,
                        icon: Icons.verified_rounded,
                        tone: AppBadgeTone.brand,
                        dense: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'اكتشف التخصص الأنسب لشغفك ومستقبلك الأكاديمي',
                    style: TextStyle(
                      fontSize: 13,
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: <Color>[c.primary, c.accent],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppShadows.glass(c),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.stairs_rounded,
                    color: c.onPrimary,
                    size: 24,
                  ),
                  PositionedDirectional(
                    top: 5,
                    start: 5,
                    child: Icon(
                      Icons.star_rounded,
                      color: c.onPrimary.withValues(alpha: 0.9),
                      size: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchBar(AppColors c) {
    return GlassCard(
      onTap: () => context.push('/chat'),
      semanticLabel: 'اسأل المستشار الأكاديمي',
      borderRadius: BorderRadius.circular(AppRadius.lg),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 24),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: c.primarySoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.auto_awesome, color: c.primary, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'اسأل NextStep AI عن أي تخصص أو مهارة...',
                style: TextStyle(fontSize: 13, color: c.textSecondary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 9,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: c.accentSoft,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: c.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'مستعد',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: c.accent,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard(AppColors c) {
    final remaining =
        (_totalQuestions - _answeredQuestions).clamp(0, _totalQuestions);
    final isComplete = _assessmentCompleted;
    final double progress =
        (_answeredQuestions / _totalQuestions).clamp(0.0, 1.0);

    return GlassCard(
      padding: const EdgeInsets.all(20),
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: c.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.flag_rounded,
                      color: c.primary,
                      size: 14,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'محور المهارات التحليلية',
                      style: TextStyle(
                        color: c.primaryText,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isComplete ? c.successSoft : c.accentSoft,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  isComplete ? 'مكتمل' : 'باقي $remaining',
                  style: TextStyle(
                    color: isComplete ? c.success : c.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            isComplete
                ? 'اكتمل تقييم الميول الأكاديمي'
                : 'استكمل تقييم الميول الأكاديمي',
            style: TextStyle(
              color: c.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isComplete
                ? 'يمكنك الآن مراجعة نتيجتك والتوصيات المبنية على إجاباتك.'
                : 'أكمل الأسئلة المتبقية لعرض توصيات مبنية على ميولك.',
            style: TextStyle(
              color: c.textSecondary,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                '$_answeredQuestions من $_totalQuestions مكتملة',
                style: TextStyle(
                  color: c.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '$_assessmentPercent%',
                style: TextStyle(
                  color: c.primary,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: Container(
              height: 8,
              width: double.infinity,
              color: c.surfaceAlt,
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: progress,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.centerStart,
                      end: AlignmentDirectional.centerEnd,
                      colors: <Color>[c.primary, c.accent],
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppPrimaryButton(
            label: isComplete ? 'عرض نتيجة التقييم' : 'متابعة التقييم الآن',
            icon: Icons.arrow_back_ios_new_rounded,
            compact: true,
            fullWidth: true,
            onPressed: () => _changeTab(1),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(AppColors c) {
    return AppAdaptiveGrid(
      minItemWidth: 104,
      maxColumns: 3,
      spacing: 10,
      children: <Widget>[
        _statCard(
          c: c,
          icon: Icons.school_rounded,
          iconBg: c.primarySoft,
          iconColor: c.primary,
          value: '--',
          label: 'المعدل التراكمي',
          badge: 'غير محدد',
          badgeColor: c.textSecondary,
          badgeBg: c.surfaceAlt,
        ),
        _statCard(
          c: c,
          icon: Icons.insights_rounded,
          iconBg: c.accentSoft,
          iconColor: c.accent,
          value: '$_assessmentPercent%',
          label: 'اكتمال التقييم',
          progress: _assessmentPercent / 100,
          progressColor: c.accent,
        ),
        _statCard(
          c: c,
          icon: Icons.auto_graph_rounded,
          iconBg: c.primarySoft,
          iconColor: c.primary,
          value: '4',
          label: 'تخصص ملائم',
          dot: c.accent,
        ),
      ],
    );
  }

  Widget _statCard({
    required AppColors c,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String value,
    required String label,
    String? badge,
    Color? badgeColor,
    Color? badgeBg,
    double? progress,
    Color? progressColor,
    Color? dot,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(12),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 17),
              ),
              const SizedBox(width: 6),
              if (badge != null)
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 5,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        badge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: badgeColor,
                        ),
                      ),
                    ),
                  ),
                )
              else if (progress != null) ...[
                const Spacer(),
                _miniProgress(progress, progressColor ?? c.accent, c),
              ] else if (dot != null) ...[
                const Spacer(),
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dot,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: c.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniProgress(double value, Color color, AppColors c) {
    return SizedBox(
      width: 22,
      height: 22,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: 1.0,
            strokeWidth: 3,
            color: c.surfaceAlt,
            strokeCap: StrokeCap.round,
          ),
          CircularProgressIndicator(
            value: value,
            strokeWidth: 3,
            color: color,
            strokeCap: StrokeCap.round,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickServices(AppColors c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppSectionHeader(
          title: 'الخدمات السريعة',
          subtitle: 'أدوات التوجيه الذكية المدعومة بالذكاء الاصطناعي',
          trailing: AppBadge(
            label: '4 خدمات',
            tone: AppBadgeTone.brand,
            dense: true,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _serviceCard(
                c: c,
                icon: Icons.psychology_rounded,
                gradient: [c.primarySoft, c.surfaceAlt],
                iconColor: c.primary,
                title: 'التقييم الذكي',
                subtitle: 'تحليل الميول والقدرات عبر 6 أسئلة قصيرة',
                badge: 'نشط الآن',
                badgeColor: c.primaryText,
                badgeBg: c.primarySoft,
                onTap: () => _changeTab(1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _serviceCard(
                c: c,
                icon: Icons.dashboard_customize_rounded,
                gradient: [c.accentSoft, c.surfaceAlt],
                iconColor: c.accent,
                title: 'التوصيات الأكاديمية',
                subtitle: 'استكشف الجامعات والمسارات المطابقة لمعدلك',
                dotColor: c.accent,
                onTap: () => _changeTab(2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _serviceCard(
                c: c,
                icon: Icons.smart_toy_rounded,
                gradient: [c.infoSoft, c.surfaceAlt],
                iconColor: c.info,
                title: 'المستشار الفوري',
                subtitle: 'محادثة تفاعلية فورية لإجابة استفساراتك',
                badge: '24/7',
                badgeColor: c.info,
                badgeBg: c.infoSoft,
                onTap: () => context.push('/chat'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _serviceCard(
                c: c,
                icon: Icons.badge_rounded,
                gradient: [c.primarySoft, c.accentSoft],
                iconColor: c.primary,
                title: 'الملف الأكاديمي',
                subtitle: 'سجل المهارات والشهادات والنتائج',
                trailingIcon: Icons.verified_user_rounded,
                trailingColor: c.accent,
                onTap: () => _changeTab(3),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _serviceCard({
    required AppColors c,
    required IconData icon,
    required List<Color> gradient,
    required Color iconColor,
    required String title,
    required String subtitle,
    String? badge,
    Color? badgeColor,
    Color? badgeBg,
    Color? dotColor,
    IconData? trailingIcon,
    Color? trailingColor,
    required VoidCallback onTap,
  }) {
    return GlassCard(
      onTap: onTap,
      semanticLabel: title,
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: gradient,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor, size: 23),
              ),
              const Spacer(),
              if (badge != null)
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: badgeColor,
                    ),
                  ),
                )
              else if (dotColor != null)
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                )
              else if (trailingIcon != null)
                Icon(trailingIcon, color: trailingColor, size: 18),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: c.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 11.5,
              color: c.textSecondary,
              height: 1.45,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendations(AppColors c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      'توصيات مقترحة لك',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  const SampleDataBadge(),
                ],
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _changeTab(2),
              child: Text(
                'عرض الكل',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: c.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _recommendationItem(
          c: c,
          icon: Icons.memory_rounded,
          iconBg: c.primarySoft,
          iconColor: c.primary,
          title: 'هندسة الذكاء الاصطناعي',
          subtitle: 'كلية علوم الحاسب والمعلومات',
          matchPercent: 98,
          badgeText: 'عالي الطلب في سوق العمل',
          badgeIcon: Icons.local_fire_department_rounded,
          badgeColor: c.primary,
          badgeBg: c.primarySoft,
          tags: ['4 سنوات', 'جامعة الملك سعود'],
          tagIcons: [Icons.schedule_rounded, Icons.location_on_rounded],
        ),
        const SizedBox(height: 12),
        _recommendationItem(
          c: c,
          icon: Icons.shield_rounded,
          iconBg: c.accentSoft,
          iconColor: c.accent,
          title: 'الأمن السيبراني والشبكات',
          subtitle: 'كلية تقنية المعلومات',
          matchPercent: 94,
          badgeText: 'مسار مستقبلي واعد',
          badgeIcon: Icons.verified_user_rounded,
          badgeColor: c.accent,
          badgeBg: c.accentSoft,
          tags: ['4 سنوات', 'جامعة الملك عبدالعزيز'],
          tagIcons: [Icons.schedule_rounded, Icons.location_on_rounded],
        ),
        const SizedBox(height: 12),
        _recommendationItem(
          c: c,
          icon: Icons.query_stats_rounded,
          iconBg: c.successSoft,
          iconColor: c.success,
          title: 'علم البيانات وتحليل النظم',
          subtitle: 'كلية العلوم وهندسة الحاسب',
          matchPercent: 89,
          badgeText: 'متزايد في قطاع الأعمال',
          badgeIcon: Icons.trending_up_rounded,
          badgeColor: c.success,
          badgeBg: c.successSoft,
          tags: ['4 سنوات'],
          tagIcons: [Icons.schedule_rounded],
        ),
      ],
    );
  }

  Widget _recommendationItem({
    required AppColors c,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required int matchPercent,
    required String badgeText,
    required IconData badgeIcon,
    required Color badgeColor,
    required Color badgeBg,
    required List<String> tags,
    required List<IconData> tagIcons,
  }) {
    return GlassCard(
      onTap: () => context.push(
        '/student/major-detail',
        extra: <String, dynamic>{
          'id': title,
          'name': title,
          'university': subtitle,
          'category': 'تخصص أكاديمي',
          'match': matchPercent,
          'duration': tags.isNotEmpty ? tags.first : '4 سنوات',
          'description': badgeText,
        },
      ),
      semanticLabel: title,
      padding: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              _matchBadge(c: c, percent: matchPercent, color: iconColor),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _tag(
                c: c,
                text: badgeText,
                color: badgeColor,
                bg: badgeBg,
                icon: badgeIcon,
              ),
              for (int i = 0; i < tags.length; i++)
                _tag(
                  c: c,
                  text: tags[i],
                  color: c.textSecondary,
                  bg: c.surfaceAlt,
                  icon: tagIcons[i],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _matchBadge({
    required AppColors c,
    required int percent,
    required Color color,
  }) {
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.22),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$percent%',
            style: TextStyle(
              color: c.onPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          Text(
            'توافق',
            style: TextStyle(
              color: c.onPrimary.withValues(alpha: 0.8),
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tag({
    required AppColors c,
    required String text,
    required Color color,
    required Color bg,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAB(AppColors c) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: c.primary.withValues(alpha: 0.28),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: FilledButton.icon(
        onPressed: () => _changeTab(1),
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 20,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
        ),
        icon: const Icon(Icons.psychology_rounded, size: 20),
        label: const Text(
          'ابدأ التقييم الذكي',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
