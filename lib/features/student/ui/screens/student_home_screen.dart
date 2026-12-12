import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nextstep_ai_app/core/helpers/hive_storage.dart';
import 'package:nextstep_ai_app/core/helpers/token_manager.dart';
import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_states.dart';
import 'package:nextstep_ai_app/core/widgets/glass_surface.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/student_main_screen.dart';

class StudentMajorRecommendation {
  const StudentMajorRecommendation({
    required this.title,
    required this.university,
    required this.matchPercent,
    required this.duration,
    required this.description,
  });

  final String title;
  final String university;
  final int matchPercent;
  final String duration;
  final String description;

  Map<String, dynamic> toRouteExtra() => <String, dynamic>{
        'id': title,
        'name': title,
        'university': university,
        'category': 'تخصص أكاديمي',
        'match': matchPercent,
        'duration': duration,
        'description': description,
      };
}

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({
    super.key,
    this.recommendationsOverride,
  });

  final List<StudentMajorRecommendation>? recommendationsOverride;

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  static const int _defaultTotalQuestions = 6;
  static const Color _lightCanvas = Color(0xFFEDF1F9);
  static const Color _lightSecondaryInk = Color(0xFF334155);
  static const Color _headerSubtitleColor = Color(0xFFDBE4FF);
  static const Color _progressTextLight = Color(0xFF0F5F59);
  static const Color _sampleBadgeBgLight = Color(0xFFFFEDD5);
  static const Color _sampleBadgeFgLight = Color(0xFF7C2D12);

  static const List<StudentMajorRecommendation> _sampleRecommendations =
      <StudentMajorRecommendation>[
    StudentMajorRecommendation(
      title: 'هندسة الذكاء الاصطناعي',
      university: 'جامعة الملك سعود',
      matchPercent: 98,
      duration: '4 سنوات',
      description: 'عالي الطلب في سوق العمل',
    ),
    StudentMajorRecommendation(
      title: 'الأمن السيبراني والشبكات',
      university: 'جامعة الملك عبدالعزيز',
      matchPercent: 94,
      duration: '4 سنوات',
      description: 'مسار مستقبلي واعد',
    ),
    StudentMajorRecommendation(
      title: 'علم البيانات وتحليل النظم',
      university: 'كلية العلوم وهندسة الحاسب',
      matchPercent: 89,
      duration: '4 سنوات',
      description: 'متزايد في قطاع الأعمال',
    ),
  ];

  String _firstName = 'طالب';
  int _answeredQuestions = 0;
  int _totalQuestions = _defaultTotalQuestions;
  bool _assessmentCompleted = false;
  bool _isLoading = true;
  String? _errorMessage;

  List<StudentMajorRecommendation> get _recommendations =>
      widget.recommendationsOverride ?? _sampleRecommendations;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final Map<String, String?> cachedUser = await TokenManager.getUserData();
      final dynamic cachedQuestions =
          await HiveStorage.getData('assessment_cache', 'questions');
      final dynamic savedAnswers =
          await HiveStorage.getData('assessment_cache', 'answers');
      final dynamic completed =
          await HiveStorage.getData('assessment_cache', 'completed');

      final int total = cachedQuestions is List && cachedQuestions.isNotEmpty
          ? cachedQuestions.length
          : _defaultTotalQuestions;
      final int rawAnswered = savedAnswers is Map ? savedAnswers.length : 0;
      final int answered = rawAnswered.clamp(0, total).toInt();
      final bool isComplete = completed == true || answered >= total;

      final String rawName = (cachedUser['name'] ?? '').trim();
      final String firstName =
          rawName.isEmpty ? 'طالب' : rawName.split(RegExp(r'\s+')).first;

      if (!mounted) return;
      setState(() {
        _firstName = firstName;
        _totalQuestions = total;
        _answeredQuestions = isComplete ? total : answered;
        _assessmentCompleted = isComplete;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _errorMessage = 'تعذّر تحميل البيانات');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _switchTab(int index) {
    StudentMainScreen.tabNotifier.value = index;
  }

  void _openMajorDetail(StudentMajorRecommendation item) {
    context.push('/student/major-detail', extra: item.toRouteExtra());
  }

  double _scrollBottomPadding(BuildContext context) {
    return 66 + 18 + MediaQuery.viewPaddingOf(context).bottom + 24;
  }

  String _headerSubtitle(int remaining) {
    if (_assessmentCompleted) return 'اكتمل تقييمك';
    if (remaining == 1) return 'بقيت خطوة واحدة وتظهر توصياتك';
    if (remaining == 2) return 'بقيت خطوتان وتظهر توصياتك';
    if (remaining >= 3 && remaining <= 10) {
      return 'بقيت $remaining خطوات وتظهر توصياتك';
    }
    return 'أكمل التقييم وتظهر توصياتك';
  }

  String _lockedNoticeText(int remaining) {
    if (remaining == 1) return 'تظهر توصياتك بعد خطوة واحدة';
    if (remaining == 2) return 'تظهر توصياتك بعد خطوتين';
    if (remaining >= 3 && remaining <= 10) {
      return 'تظهر توصياتك بعد $remaining خطوات';
    }
    return 'تظهر توصياتك بعد إكمال التقييم';
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final Color canvasColor = c.isDark ? c.background : _lightCanvas;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: canvasColor,
        body: _SharpCircleCanvas(
          backgroundColor: canvasColor,
          isDark: c.isDark,
          child: BackdropGroup(
            child: SafeArea(
              bottom: false,
              child: _isLoading
                  ? _buildLoading(context, c)
                  : _errorMessage != null
                      ? _buildError(context, c)
                      : _buildContent(context, c),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoading(BuildContext context, AppColors c) {
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsetsDirectional.fromSTEB(
        20,
        28,
        20,
        _scrollBottomPadding(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildHeader(c, subtitleOverride: 'جاري تحميل بياناتك...'),
          const SizedBox(height: 28),
          const GlassSurface(
            borderRadius: BorderRadius.all(Radius.circular(28)),
            child: SizedBox(height: 256),
          ),
          const SizedBox(height: 16),
          const GlassSurface(
            borderRadius: BorderRadius.all(Radius.circular(20)),
            child: SizedBox(height: 56),
          ),
          const SizedBox(height: 16),
          const GlassSurface(
            borderRadius: BorderRadius.all(Radius.circular(24)),
            child: SizedBox(height: 124),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, AppColors c) {
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        20,
        28,
        20,
        _scrollBottomPadding(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildHeader(c, subtitleOverride: 'تعذّر تحديث التقييم'),
          const Spacer(),
          GlassSurface(
            borderRadius: BorderRadius.circular(28),
            padding: const EdgeInsets.all(20),
            child: AppErrorState(
              message: _errorMessage!,
              onRetry: _loadData,
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, AppColors c) {
    final int remaining =
        (_totalQuestions - _answeredQuestions).clamp(0, _totalQuestions);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: EdgeInsetsDirectional.fromSTEB(
        20,
        28,
        20,
        _scrollBottomPadding(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildHeader(c, subtitleOverride: _headerSubtitle(remaining)),
          const SizedBox(height: 28),
          if (_assessmentCompleted)
            _buildCompletedHero(c)
          else
            _buildInProgressHero(c),
          const SizedBox(height: 16),
          _buildAskBar(c),
          if (!_assessmentCompleted) ...<Widget>[
            const SizedBox(height: 16),
            _buildLockedNotice(c, remaining),
            const SizedBox(height: 16),
            _buildServicesPanel(c),
          ] else ...<Widget>[
            const SizedBox(height: 20),
            _buildOtherRecommendations(c),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(AppColors c, {required String subtitleOverride}) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'مرحباً $_firstName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 26,
                    height: 36 / 26,
                    fontWeight: FontWeight.w700,
                    color: c.onPrimary,
                  ),
                ),
                Text(
                  subtitleOverride,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 13,
                    height: 1.4,
                    fontWeight: FontWeight.w400,
                    color: _headerSubtitleColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _HeaderGlassButton(
            icon: Icons.notifications_none_rounded,
            tooltip: 'الإشعارات',
            badgeCount: 3,
            onTap: () => context.push('/student/notifications'),
          ),
          const SizedBox(width: 8),
          _HeaderGlassButton(
            icon: Icons.menu_rounded,
            tooltip: 'القائمة',
            onTap: () => Scaffold.of(context).openDrawer(),
          ),
        ],
      ),
    );
  }

  Widget _buildInProgressHero(AppColors c) {
    final int nextStep = (_answeredQuestions + 1).clamp(1, _totalQuestions);
    final String buttonLabel = _answeredQuestions == 0
        ? 'ابدأ الخطوة 1'
        : 'تابع الخطوة $nextStep';
    final Color progressColor = c.isDark ? c.accent : _progressTextLight;
    final Color unfilledStepColor =
        c.primary.withValues(alpha: c.isDark ? 0.22 : 0.14);

    return GlassSurface(
      borderRadius: BorderRadius.circular(28),
      padding: const EdgeInsets.all(22),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 212),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Flexible(
                  child: Text(
                    'تقييم الميول',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '$_answeredQuestions من $_totalQuestions',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: progressColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _RisingStaircase(
              answered: _answeredQuestions,
              total: _totalQuestions,
              filledColor: c.primary,
              unfilledColor: unfilledStepColor,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: FilledButton(
                onPressed: () => _switchTab(1),
                style: FilledButton.styleFrom(
                  backgroundColor: c.primary,
                  foregroundColor: c.onPrimary,
                  minimumSize: const Size(0, 52),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  textStyle: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        buttonLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedHero(AppColors c) {
    final Color secondaryInk = c.isDark ? c.textSecondary : _lightSecondaryInk;

    if (_recommendations.isEmpty) {
      return GlassSurface(
        borderRadius: BorderRadius.circular(28),
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'لا توجد توصيات متاحة حالياً',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'أعد التقييم أو اسأل المستشار الأكاديمي لاكتشاف التخصصات الأنسب لك.',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 13,
                color: secondaryInk,
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: () => _switchTab(1),
                style: FilledButton.styleFrom(
                  backgroundColor: c.primary,
                  foregroundColor: c.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('إعادة التقييم'),
              ),
            ),
          ],
        ),
      );
    }

    final StudentMajorRecommendation bestMatch = _recommendations.first;

    return GlassSurface(
      borderRadius: BorderRadius.circular(28),
      padding: const EdgeInsets.all(22),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 192),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'أقرب تخصص لك',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 13,
                color: secondaryInk,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              bestMatch.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              bestMatch.university,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: 13,
                color: secondaryInk,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: <Widget>[
                        Text(
                          '${bestMatch.matchPercent}%',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 48,
                            height: 60 / 48,
                            fontWeight: FontWeight.w800,
                            color: c.primary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'توافق',
                          style: TextStyle(
                            fontFamily: AppTheme.fontFamily,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: () => _openMajorDetail(bestMatch),
                    style: FilledButton.styleFrom(
                      backgroundColor: c.primary,
                      foregroundColor: c.onPrimary,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      textStyle: const TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            'التفاصيل',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(Icons.arrow_forward_rounded, size: 17),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAskBar(AppColors c) {
    final Color secondaryInk = c.isDark ? c.textSecondary : _lightSecondaryInk;

    return GlassSurface(
      borderRadius: BorderRadius.circular(20),
      child: Semantics(
        button: true,
        label: 'اسأل عن أي تخصص',
        child: InkWell(
          onTap: () => context.push('/chat'),
          borderRadius: BorderRadius.circular(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 6, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'اسأل عن أي تخصص',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: secondaryInk,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: c.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 20,
                      color: c.onPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLockedNotice(AppColors c, int remaining) {
    return GlassSurface(
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 32),
        child: Center(
          child: Text(
            _lockedNoticeText(remaining),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: c.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildServicesPanel(AppColors c) {
    final Color dividerColor =
        c.isDark ? c.divider : const Color(0x140F172A);

    return GlassSurface(
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _PanelActionRow(
            title: 'الملف الأكاديمي',
            subtitle: 'المهارات والشهادات',
            trailing: Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: c.primary,
            ),
            dividerColor: dividerColor,
            showDivider: true,
            onTap: () => _switchTab(3),
          ),
          _PanelActionRow(
            title: 'اسأل المستشار',
            subtitle: 'عن الكليات والجامعات',
            trailing: Icon(
              Icons.chevron_right_rounded,
              size: 22,
              color: c.primary,
            ),
            dividerColor: dividerColor,
            showDivider: false,
            onTap: () => context.push('/chat'),
          ),
        ],
      ),
    );
  }

  Widget _buildOtherRecommendations(AppColors c) {
    final List<StudentMajorRecommendation> others =
        _recommendations.skip(1).take(2).toList();
    final Color dividerColor =
        c.isDark ? c.divider : const Color(0x140F172A);
    final Color badgeBg = c.isDark ? c.warningSoft : _sampleBadgeBgLight;
    final Color badgeFg = c.isDark ? c.warning : _sampleBadgeFgLight;

    if (_recommendations.isEmpty) {
      return GlassSurface(
        borderRadius: BorderRadius.circular(24),
        padding: const EdgeInsets.all(16),
        child: AppEmptyState(
          icon: Icons.explore_outlined,
          title: 'لا توجد توصيات بعد',
          message: 'يمكنك سؤال المستشار الأكاديمي عن التخصصات المتاحة.',
          actionLabel: 'اسأل المستشار',
          onAction: () => context.push('/chat'),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Flexible(
                child: Text(
                  'توصيات أخرى',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'بيانات تجريبية',
                  style: TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: badgeFg,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GlassSurface(
          borderRadius: BorderRadius.circular(24),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final StudentMajorRecommendation item in others)
                _PanelActionRow(
                  title: item.title,
                  subtitle: item.university,
                  trailing: Text(
                    '${item.matchPercent}%',
                    style: TextStyle(
                      fontFamily: AppTheme.fontFamily,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: c.primary,
                    ),
                  ),
                  dividerColor: dividerColor,
                  showDivider: true,
                  onTap: () => _openMajorDetail(item),
                ),
              _PanelActionRow(
                title: 'كل التوصيات',
                subtitle: 'عرض القائمة',
                trailing: Icon(
                  Icons.chevron_right_rounded,
                  size: 22,
                  color: c.primary,
                ),
                dividerColor: dividerColor,
                showDivider: false,
                onTap: () => _switchTab(2),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SharpCircleCanvas extends StatelessWidget {
  const _SharpCircleCanvas({
    required this.backgroundColor,
    required this.isDark,
    required this.child,
  });

  final Color backgroundColor;
  final bool isDark;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final Color navyCircle =
        isDark ? const Color(0xFF172D6B) : const Color(0xFF1E3A8A);
    final Color tealCircle =
        isDark ? const Color(0xFF0F766E) : const Color(0xFF2DD4BF);
    final Color indigoCircle =
        isDark ? const Color(0xFF4338CA) : const Color(0xFF818CF8);

    return ColoredBox(
      color: backgroundColor,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double topCircleSize = math.max(540, constraints.maxWidth + 150);

          return Stack(
            fit: StackFit.expand,
            children: <Widget>[
              RepaintBoundary(
                child: IgnorePointer(
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      PositionedDirectional(
                        top: -200,
                        start: -90,
                        child: _SolidCircle(
                          size: topCircleSize,
                          color: navyCircle,
                        ),
                      ),
                      PositionedDirectional(
                        top: 250,
                        end: -90,
                        child: _SolidCircle(
                          size: 230,
                          color: tealCircle,
                        ),
                      ),
                      PositionedDirectional(
                        top: 580,
                        start: -70,
                        child: _SolidCircle(
                          size: 220,
                          color: indigoCircle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              child,
            ],
          );
        },
      ),
    );
  }
}

class _SolidCircle extends StatelessWidget {
  const _SolidCircle({
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      ),
    );
  }
}

class _HeaderGlassButton extends StatelessWidget {
  const _HeaderGlassButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Semantics(
            button: true,
            label: tooltip,
            child: Material(
              color: Colors.white.withValues(alpha: 0.14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: Colors.white.withValues(alpha: 0.30),
                  width: 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(icon, size: 21, color: Colors.white),
                ),
              ),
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
}

class _RisingStaircase extends StatelessWidget {
  const _RisingStaircase({
    required this.answered,
    required this.total,
    required this.filledColor,
    required this.unfilledColor,
  });

  final int answered;
  final int total;
  final Color filledColor;
  final Color unfilledColor;

  @override
  Widget build(BuildContext context) {
    final int steps = math.max(1, total);

    return Semantics(
      label: 'تقدم التقييم $answered من $steps',
      child: SizedBox(
        height: 88,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List<Widget>.generate(steps, (int index) {
            final double height =
                steps == 1 ? 88.0 : 28.0 + (60.0 * index / (steps - 1));
            final bool filled = index < answered;

            return Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.only(
                  end: index < steps - 1 ? 8 : 0,
                ),
                child: Container(
                  height: height,
                  decoration: BoxDecoration(
                    color: filled ? filledColor : unfilledColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _PanelActionRow extends StatelessWidget {
  const _PanelActionRow({
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.dividerColor,
    required this.showDivider,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final Widget trailing;
  final Color dividerColor;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final Color secondaryInk =
        c.isDark ? c.textSecondary : _StudentHomeScreenState._lightSecondaryInk;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: showDivider
              ? BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: dividerColor, width: 1),
                  ),
                )
              : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: secondaryInk,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}
