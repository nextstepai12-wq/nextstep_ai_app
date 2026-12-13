import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_responsive.dart';
import 'package:nextstep_ai_app/core/widgets/app_section_header.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';
import 'package:nextstep_ai_app/core/widgets/glass_surface.dart';

import '../widgets/training_center_drawer.dart';

class TrainingCenterHomeScreen extends StatefulWidget {
  const TrainingCenterHomeScreen({super.key});

  @override
  State<TrainingCenterHomeScreen> createState() =>
      _TrainingCenterHomeScreenState();
}

class _TrainingCenterHomeScreenState extends State<TrainingCenterHomeScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();

  late final AnimationController _waveController;
  late final Animation<double> _waveAnimation;

  Timer? _countdownTimer;
  int _remainingSeconds =
      const Duration(days: 2, hours: 14, minutes: 30).inSeconds;

  String _selectedCategory = 'الكل';
  String _searchQuery = '';

  List<_ProgramMock> get _filteredPrograms {
    final query = _searchQuery.trim().toLowerCase();
    return _programs.where((program) {
      final matchesCategory =
          _selectedCategory == 'الكل' || program.category == _selectedCategory;
      final matchesSearch = query.isEmpty ||
          program.title.toLowerCase().contains(query) ||
          program.category.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  List<_InstructorMock> get _filteredInstructors {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _instructors;
    return _instructors
        .where(
          (instructor) =>
              instructor.name.toLowerCase().contains(query) ||
              instructor.specialty.toLowerCase().contains(query),
        )
        .toList();
  }

  static const String _companyName = 'معهد القادة المعتمد للتدريب';
  static const String _location = 'الرياض، المملكة العربية السعودية';

  final List<String> _categories = const [
    'الكل',
    'برمجة',
    'إدارة أعمال',
    'تسويق',
    'تصميم',
    'لغات',
  ];

  final List<_ProgramMock> _programs = const [
    _ProgramMock(
      id: 'p1',
      title: 'تحليل البيانات المتقدم باستخدام Python',
      category: 'برمجة',
      hours: 30,
      rating: 4.8,
      price: 450,
      oldPrice: 600,
      enrolled: 128,
      status: 'الأكثر طلباً',
      tone: _MockTone.success,
      imageSeed: 'datascience',
    ),
    _ProgramMock(
      id: 'p2',
      title: 'استراتيجيات التسويق الرقمي ونمو الشركات',
      category: 'تسويق',
      hours: 20,
      rating: 4.9,
      price: 380,
      oldPrice: 520,
      enrolled: 96,
      status: 'موصى به',
      tone: _MockTone.warning,
      imageSeed: 'marketing',
    ),
    _ProgramMock(
      id: 'p3',
      title: 'تصميم واجهات وتجربة المستخدم Figma & UI',
      category: 'تصميم',
      hours: 25,
      rating: 4.7,
      price: 420,
      oldPrice: 550,
      enrolled: 74,
      status: 'معتمد',
      tone: _MockTone.brand,
      imageSeed: 'uidesign',
    ),
    _ProgramMock(
      id: 'p4',
      title: 'أساسيات الأمن السيبراني واختبار الاختراق',
      category: 'برمجة',
      hours: 35,
      rating: 4.6,
      price: 550,
      oldPrice: 700,
      enrolled: 152,
      status: 'نشط',
      tone: _MockTone.success,
      imageSeed: 'cybersecurity',
    ),
  ];

  final List<_InstructorMock> _instructors = const [
    _InstructorMock(
      name: 'د. سارة الحربي',
      specialty: 'الذكاء الاصطناعي',
      rating: 4.9,
      avatar: 'https://i.pravatar.cc/160?img=47',
    ),
    _InstructorMock(
      name: 'م. خالد العتيبي',
      specialty: 'إدارة المشاريع',
      rating: 4.8,
      avatar: 'https://i.pravatar.cc/160?img=12',
    ),
    _InstructorMock(
      name: 'د. محمد الزهراني',
      specialty: 'التسويق الرقمي',
      rating: 4.7,
      avatar: 'https://i.pravatar.cc/160?img=33',
    ),
    _InstructorMock(
      name: 'أ. نورة القحطاني',
      specialty: 'تصميم UX',
      rating: 4.9,
      avatar: 'https://i.pravatar.cc/160?img=45',
    ),
    _InstructorMock(
      name: 'د. عبدالله الشمري',
      specialty: 'الأمن السيبراني',
      rating: 4.8,
      avatar: 'https://i.pravatar.cc/160?img=15',
    ),
  ];

  final List<_SessionMock> _sessions = const [
    _SessionMock(
      day: '18',
      month: 'أكتوبر',
      title: 'ورشة مقدمة في الذكاء الاصطناعي التوليدي للأعمال',
      time: '07:00 م - 09:00 م',
      mode: 'عبر زووم (مباشر)',
      online: true,
      tone: _MockTone.brand,
    ),
    _SessionMock(
      day: '21',
      month: 'أكتوبر',
      title: 'دورة مهارات التفاوض والإقناع للمدراء والقادة',
      time: '06:30 م - 08:30 م',
      mode: 'الرياض (حضوري)',
      online: false,
      tone: _MockTone.warning,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _waveAnimation = Tween<double>(begin: -0.18, end: 0.18).animate(
      CurvedAnimation(parent: _waveController, curve: Curves.easeInOut),
    );

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_remainingSeconds > 0) _remainingSeconds--;
      });
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _searchController.dispose();
    _waveController.dispose();
    super.dispose();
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
        showTopCircle: true,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildHeader(context),
              const SizedBox(height: AppSpacing.xl),
              AppPageBody(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SampleDataBadge(),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _buildCategories(context),
                    const SizedBox(height: AppSpacing.sm),
                    _buildActiveProgramCard(context),
                    const SizedBox(height: AppSpacing.xl),
                    _buildProgramsSection(context),
                    const SizedBox(height: AppSpacing.xl),
                    _buildInstructorsSection(context),
                    const SizedBox(height: AppSpacing.xl),
                    _buildOfferBanner(context),
                    const SizedBox(height: AppSpacing.xl),
                    _buildSessionsSection(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final AppColors c = context.appColors;
    final double topInset = MediaQuery.paddingOf(context).top;

    return Stack(
      clipBehavior: Clip.none,
      children: <Widget>[
        SizedBox(
          width: double.infinity,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              topInset + AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xxl + AppSpacing.lg,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(child: _buildGreeting(context)),
                const SizedBox(width: AppSpacing.xs),
                AppIconAction(
                  icon: Icons.chat_bubble_outline_rounded,
                  tooltip: 'المحادثات',
                  onPressed: () => _comingSoon(context, 'المحادثات'),
                  background: c.onPrimary.withValues(alpha: 0.14),
                  foreground: c.onPrimary,
                  size: 44,
                ),
                const SizedBox(width: AppSpacing.xs),
                AppIconAction(
                  icon: Icons.notifications_none_rounded,
                  tooltip: 'الإشعارات',
                  badgeCount: 1,
                  onPressed: () =>
                      context.push('/training-center/notifications'),
                  background: c.onPrimary.withValues(alpha: 0.14),
                  foreground: c.onPrimary,
                  size: 44,
                ),
                const SizedBox(width: AppSpacing.xs),
                AppIconAction(
                  icon: Icons.menu_rounded,
                  tooltip: 'القائمة',
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  background: c.onPrimary.withValues(alpha: 0.14),
                  foreground: c.onPrimary,
                  size: 44,
                ),
              ],
            ),
          ),
        ),
        PositionedDirectional(
          start: AppSpacing.md,
          end: AppSpacing.md,
          bottom: -26,
          child: _buildSearchBar(context),
        ),
      ],
    );
  }

  Widget _buildGreeting(BuildContext context) {
    final AppColors c = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Flexible(
              child: Text.rich(
                const TextSpan(
                  children: <InlineSpan>[
                    TextSpan(text: 'صباح الخير، '),
                    TextSpan(
                      text: _companyName,
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.titleMedium?.copyWith(
                  color: c.onPrimary,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.xxs),
            RotationTransition(
              turns: _waveAnimation,
              child: Icon(
                Icons.waving_hand_rounded,
                size: 18,
                color: c.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Row(
          children: <Widget>[
            Icon(
              Icons.location_on_rounded,
              size: 15,
              color: c.warning,
            ),
            const SizedBox(width: AppSpacing.xxs),
            Flexible(
              child: Text(
                _location,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.bodySmall?.copyWith(
                  color: c.onPrimary.withValues(alpha: 0.82),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    final AppColors c = context.appColors;
    return Semantics(
      label: 'البحث في البرامج والمدربين',
      textField: true,
      child: GlassSurface(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: <Widget>[
              Icon(Icons.search_rounded, size: 22, color: c.textHint),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  textAlign: TextAlign.start,
                  style: context.textStyles.bodyMedium,
                  decoration: InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    hintText: 'ابحث عن برنامج أو مدرب...',
                    hintStyle: context.textStyles.bodyMedium?.copyWith(
                      color: c.textHint,
                    ),
                  ),
                ),
              ),
              if (_searchQuery.isNotEmpty)
                _searchAction(
                  context,
                  icon: Icons.close_rounded,
                  tooltip: 'مسح البحث',
                  onTap: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              else
                _searchAction(
                  context,
                  icon: Icons.tune_rounded,
                  tooltip: 'إعادة ضبط الفلاتر',
                  onTap: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                      _selectedCategory = 'الكل';
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _searchAction(
    BuildContext context, {
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    final AppColors c = context.appColors;
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: c.surfaceAlt,
        foregroundColor: c.textSecondary,
        minimumSize: const Size(44, 44),
      ),
      icon: Icon(icon, size: 18),
    );
  }

  Widget _buildCategories(BuildContext context) {
    final AppColors c = context.appColors;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (context, index) {
          final String label = _categories[index];
          final bool active = label == _selectedCategory;
          return Semantics(
            button: true,
            selected: active,
            label: 'تصنيف $label',
            child: InkWell(
              onTap: () => setState(() => _selectedCategory = label),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: active ? c.warning : c.glassFill,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: active ? null : Border.all(color: c.glassBorder),
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      active ? Icons.stars_rounded : Icons.local_offer_outlined,
                      size: 15,
                      color: active
                          ? (c.isDark ? const Color(0xFF231400) : Colors.white)
                          : c.textHint,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Text(
                      label,
                      style: context.textStyles.labelLarge?.copyWith(
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active
                            ? (c.isDark
                                ? const Color(0xFF231400)
                                : Colors.white)
                            : c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActiveProgramCard(BuildContext context) {
    final AppColors c = context.appColors;
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push(
        '/training-center/program-details',
        extra: 'p1',
      ),
      semanticLabel: 'إدارة البرنامج النشط',
      child: Stack(
        children: <Widget>[
          PositionedDirectional(
            top: 0,
            bottom: 0,
            start: 0,
            child: Container(width: 5, color: c.warning),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    AppBadge(
                      label: 'البرنامج النشط',
                      tone: AppBadgeTone.warning,
                      showDot: true,
                    ),
                    const Spacer(),
                    Text(
                      'الإشغال 65%',
                      style: context.textStyles.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'دورة إدارة المشاريع الاحترافية PMP®',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.verified_rounded,
                      size: 15,
                      color: c.primary,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Flexible(
                      child: Text(
                        'المدرب: م. خالد العتيبي',
                        style: context.textStyles.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: <Widget>[
                    Text(
                      '65%',
                      style: context.textStyles.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: c.primary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Flexible(
                      child: Text(
                        'من المقاعد محجوزة',
                        style: context.textStyles.bodySmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: c.textHint,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Flexible(
                      child: Text(
                        'متبقي 35 مقعداً',
                        style: context.textStyles.bodySmall?.copyWith(
                          color: c.textHint,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                _buildProgressBar(context, 0.65),
                const SizedBox(height: AppSpacing.md),
                AppPrimaryButton(
                  label: 'إدارة البرنامج',
                  icon: Directionality.of(context) == TextDirection.rtl
                      ? Icons.arrow_back_rounded
                      : Icons.arrow_forward_rounded,
                  onPressed: () => context.push(
                    '/training-center/program-details',
                    extra: 'p1',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context, double value) {
    final AppColors c = context.appColors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: SizedBox(
        height: 8,
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: ColoredBox(color: c.surfaceAlt),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: FractionallySizedBox(
                widthFactor: value,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[c.warning, c.warning],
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

  Widget _buildProgramsSection(BuildContext context) {
    final programs = _filteredPrograms;
    final double cardHeight =
        272 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppSectionHeader(
          title: 'برامجك التدريبية',
          icon: Icons.school_rounded,
          actionLabel: 'عرض الكل',
          onAction: () => context.push('/training-center/programs'),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (programs.isEmpty)
          _buildFilteredEmptyState(
            context,
            icon: Icons.search_off_rounded,
            message: 'لا توجد برامج مطابقة',
            hint: 'جرّب تصنيفاً آخر أو غيّر كلمة البحث',
          )
        else
          SizedBox(
            height: cardHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: programs.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) =>
                  _buildProgramCard(context, programs[index]),
            ),
          ),
      ],
    );
  }

  Widget _buildFilteredEmptyState(
    BuildContext context, {
    required IconData icon,
    required String message,
    required String hint,
  }) {
    final AppColors c = context.appColors;
    return AppCard(
      child: Column(
        children: <Widget>[
          Icon(icon, size: 34, color: c.textHint),
          const SizedBox(height: AppSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.textStyles.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: context.textStyles.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildProgramCard(BuildContext context, _ProgramMock program) {
    final AppColors c = context.appColors;
    final Color statusColor = switch (program.tone) {
      _MockTone.success => c.success,
      _MockTone.warning => c.warning,
      _MockTone.brand => c.primary,
    };
    final Color statusText = program.tone == _MockTone.warning
        ? (c.isDark ? const Color(0xFF231400) : Colors.white)
        : Colors.white;

    return SizedBox(
      width: 240,
      child: AppCard(
        padding: EdgeInsets.zero,
        onTap: () => context.push(
          '/training-center/program-details',
          extra: program.id,
        ),
        semanticLabel: program.title,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              height: 124,
              child: Stack(
                children: <Widget>[
                  _remoteImage(
                    context,
                    program.imageSeed,
                    width: 240,
                    height: 124,
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: AlignmentDirectional.topCenter,
                          end: AlignmentDirectional.bottomCenter,
                          colors: <Color>[
                            Colors.black.withValues(alpha: 0.0),
                            Colors.black.withValues(alpha: 0.35),
                          ],
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    top: AppSpacing.xs,
                    start: AppSpacing.xs,
                    child: Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.xs,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        program.status,
                        style: context.textStyles.labelSmall?.copyWith(
                          color: statusText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    bottom: -18,
                    end: AppSpacing.sm,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: c.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: c.surface, width: 2),
                      ),
                      child: Icon(
                        Icons.school_rounded,
                        size: 18,
                        color: c.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.xxs,
              ),
              child: Text(
                program.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.sm,
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.timer_outlined,
                    size: 14,
                    color: c.textHint,
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Text(
                    '${program.hours} ساعة',
                    style: context.textStyles.bodySmall,
                  ),
                  const Spacer(),
                  Icon(
                    Icons.star_rounded,
                    size: 15,
                    color: c.warning,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    program.rating.toStringAsFixed(1),
                    style: context.textStyles.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.sm,
                AppSpacing.xxs,
                AppSpacing.sm,
                AppSpacing.sm,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    program.price.toStringAsFixed(0),
                    style: context.textStyles.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: c.primary,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(bottom: 2),
                    child: Text(
                      'ر.س',
                      style: context.textStyles.labelSmall?.copyWith(
                        color: c.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Flexible(
                    child: Text(
                      '${program.oldPrice.toStringAsFixed(0)} ر.س',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.bodySmall?.copyWith(
                        decoration: TextDecoration.lineThrough,
                        color: c.textHint,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.bookmark_border_rounded,
                    size: 20,
                    color: c.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructorsSection(BuildContext context) {
    final instructors = _filteredInstructors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppSectionHeader(
          title: 'مدربون متميزون',
          icon: Icons.business_center_rounded,
          actionLabel: 'عرض الكل',
          onAction: () => context.push('/training-center/instructors'),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (instructors.isEmpty)
          _buildFilteredEmptyState(
            context,
            icon: Icons.person_search_rounded,
            message: 'لا يوجد مدربون مطابقون',
            hint: 'جرّب البحث باسم أو تخصص مختلف',
          )
        else
          SizedBox(
            height: 148,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: instructors.length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) =>
                  _buildInstructorItem(context, instructors[index]),
            ),
          ),
      ],
    );
  }

  Widget _buildInstructorItem(BuildContext context, _InstructorMock item) {
    final AppColors c = context.appColors;
    return Semantics(
      button: true,
      label: '${item.name}، ${item.specialty}',
      child: InkWell(
        onTap: () => context.push('/training-center/instructors'),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: SizedBox(
          width: 88,
          child: Column(
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Container(
                    width: 64,
                    height: 64,
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: c.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: c.divider),
                    ),
                    child: ClipOval(
                      child: Image.network(
                        item.avatar,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: c.primarySoft,
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.person_rounded,
                            size: 28,
                            color: c.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    bottom: 0,
                    start: -2,
                    child: Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: c.glassFill,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                        border: Border.all(color: c.glassBorder),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            Icons.star_rounded,
                            size: 12,
                            color: c.warning,
                          ),
                          const SizedBox(width: 1),
                          Text(
                            item.rating.toStringAsFixed(1),
                            style: context.textStyles.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.textStyles.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                item.specialty,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.textStyles.bodySmall?.copyWith(
                  color: c.textHint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOfferBanner(BuildContext context) {
    final AppColors c = context.appColors;
    final Color onAccent = c.isDark ? const Color(0xFF231400) : Colors.white;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: <Color>[c.warning, c.warning]),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.floating(c),
      ),
      child: Stack(
        children: <Widget>[
          PositionedDirectional(
            top: -46,
            start: -46,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: onAccent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          PositionedDirectional(
            bottom: -50,
            end: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: onAccent.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.bolt_rounded, size: 20, color: onAccent),
                    const SizedBox(width: AppSpacing.xxs),
                    Expanded(
                      child: Text(
                        'عرض محدود: وفّر 30% عند الترقية للباقة الاحترافية',
                        style: context.textStyles.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: onAccent,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'برامج غير محدودة، تقارير متقدمة، ودعم أولوية لمركزك التدريبي.',
                  style: context.textStyles.bodySmall?.copyWith(
                    height: 1.6,
                    color: onAccent.withValues(alpha: 0.95),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    _countdownPill(
                      context,
                      _twoDigits(_remainingSeconds ~/ 86400),
                      'يوم',
                    ),
                    _countdownColon(context),
                    _countdownPill(
                      context,
                      _twoDigits((_remainingSeconds % 86400) ~/ 3600),
                      'ساعة',
                    ),
                    _countdownColon(context),
                    _countdownPill(
                      context,
                      _twoDigits((_remainingSeconds % 3600) ~/ 60),
                      'دقيقة',
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    FilledButton.icon(
                      onPressed: () =>
                          context.push('/training-center/settings'),
                      style: FilledButton.styleFrom(
                        backgroundColor: c.primary,
                        foregroundColor: c.onPrimary,
                        minimumSize: const Size(44, 44),
                      ),
                      icon: Directionality.of(context) == TextDirection.rtl
                          ? const Icon(Icons.arrow_back_rounded, size: 16)
                          : const Icon(Icons.arrow_forward_rounded, size: 16),
                      label: const Text('ترقية الباقة'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _countdownPill(BuildContext context, String value, String label) {
    final AppColors c = context.appColors;
    final Color onAccent = c.isDark ? const Color(0xFF231400) : Colors.white;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          constraints: const BoxConstraints(minWidth: 40),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.xxs,
            vertical: AppSpacing.xxs,
          ),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(AppRadius.xs),
          ),
          child: Text(
            value,
            style: context.textStyles.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: c.primary,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: context.textStyles.labelSmall?.copyWith(
            fontSize: 12,
            color: onAccent.withValues(alpha: 0.9),
          ),
        ),
      ],
    );
  }

  Widget _countdownColon(BuildContext context) {
    final AppColors c = context.appColors;
    final Color onAccent = c.isDark ? const Color(0xFF231400) : Colors.white;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.md),
      child: Text(
        ':',
        style: context.textStyles.titleMedium?.copyWith(color: onAccent),
      ),
    );
  }

  Widget _buildSessionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppSectionHeader(
          title: 'ورش وجلسات هذا الأسبوع',
          icon: Icons.event_rounded,
          actionLabel: 'عرض الجدول',
          onAction: () => context.push('/training-center/programs'),
        ),
        const SizedBox(height: AppSpacing.sm),
        ..._sessions.map(
          (session) => Padding(
            padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
            child: _buildSessionCard(context, session),
          ),
        ),
      ],
    );
  }

  Widget _buildSessionCard(BuildContext context, _SessionMock session) {
    final AppColors c = context.appColors;
    final Color accent = switch (session.tone) {
      _MockTone.success => c.success,
      _MockTone.warning => c.warning,
      _MockTone.brand => c.primary,
    };
    final Color onAccent = session.tone == _MockTone.warning && !c.isDark
        ? Colors.white
        : Colors.white;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: <Widget>[
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  session.day,
                  style: context.textStyles.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    height: 1.0,
                    color: onAccent,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  session.month,
                  style: context.textStyles.labelSmall?.copyWith(
                    color: onAccent.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  session.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Row(
                  children: <Widget>[
                    Icon(
                      session.online
                          ? Icons.videocam_outlined
                          : Icons.location_on_outlined,
                      size: 14,
                      color: accent,
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Expanded(
                      child: Text(
                        '${session.time} • ${session.mode}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.bodySmall?.copyWith(
                          color: c.textHint,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          TextButton(
            onPressed: () => _comingSoon(context, 'إدارة الجلسة'),
            style: TextButton.styleFrom(
              foregroundColor: c.warning,
              minimumSize: const Size(44, 44),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  'إدارة',
                  style: context.textStyles.labelLarge?.copyWith(
                    color: c.warning,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.arrow_back_rounded
                      : Icons.arrow_forward_rounded,
                  size: 15,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _remoteImage(
    BuildContext context,
    String seed, {
    required double width,
    required double height,
  }) {
    final AppColors c = context.appColors;
    return Image.network(
      'https://picsum.photos/seed/$seed/${width.toInt()}/${height.toInt()}',
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(gradient: AppGradients.hero(c)),
        alignment: Alignment.center,
        child: Icon(
          Icons.image_outlined,
          size: 30,
          color: c.onPrimary.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  void _comingSoon(BuildContext context, String label) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$label: قريباً'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }
}

class _ProgramMock {
  final String id;
  final String title;
  final String category;
  final int hours;
  final double rating;
  final double price;
  final double oldPrice;
  final int enrolled;
  final String status;
  final _MockTone tone;
  final String imageSeed;

  const _ProgramMock({
    required this.id,
    required this.title,
    required this.category,
    required this.hours,
    required this.rating,
    required this.price,
    required this.oldPrice,
    required this.enrolled,
    required this.status,
    required this.tone,
    required this.imageSeed,
  });
}

class _InstructorMock {
  final String name;
  final String specialty;
  final double rating;
  final String avatar;

  const _InstructorMock({
    required this.name,
    required this.specialty,
    required this.rating,
    required this.avatar,
  });
}

class _SessionMock {
  final String day;
  final String month;
  final String title;
  final String time;
  final String mode;
  final bool online;
  final _MockTone tone;

  const _SessionMock({
    required this.day,
    required this.month,
    required this.title,
    required this.time,
    required this.mode,
    required this.online,
    required this.tone,
  });
}

enum _MockTone { success, warning, brand }
