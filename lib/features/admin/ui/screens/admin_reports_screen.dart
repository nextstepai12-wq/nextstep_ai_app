import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import 'package:nextstep_ai_app/core/helpers/hive_storage.dart';
import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_page_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_responsive.dart';
import 'package:nextstep_ai_app/core/widgets/app_section_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_snack.dart';
import 'package:nextstep_ai_app/core/widgets/app_states.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';
import 'package:nextstep_ai_app/features/admin/data/models/program_model.dart';
import 'package:nextstep_ai_app/features/admin/data/repos/program_repository.dart';
import 'package:nextstep_ai_app/features/admin/ui/widgets/admin_widgets.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  final ProgramRepository _programRepository = ProgramRepository();

  bool _isLoading = true;
  String _selectedPeriod = 'كل الوقت';
  String _selectedReportType = 'عام';

  List<Map<String, dynamic>> _users = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _universities = <Map<String, dynamic>>[];
  List<ProgramModel> _programs = <ProgramModel>[];
  DateTime _loadedAt = DateTime.now();

  static const List<String> _periods = <String>[
    'هذا الأسبوع',
    'هذا الشهر',
    'هذا العام',
    'كل الوقت',
  ];

  static const List<String> _reportTypes = <String>[
    'عام',
    'المستخدمين',
    'الجامعات',
    'التخصصات',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    List<Map<String, dynamic>> users = <Map<String, dynamic>>[];
    List<Map<String, dynamic>> universities = <Map<String, dynamic>>[];
    List<ProgramModel> programs = <ProgramModel>[];

    try {
      final dynamic cachedUsers =
          await HiveStorage.getData('users_cache', 'users');
      if (cachedUsers is List) {
        users = List<Map<String, dynamic>>.from(cachedUsers);
      }
    } catch (_) {}

    try {
      final dynamic cachedUniversities =
          await HiveStorage.getData('universities_cache', 'universities');
      if (cachedUniversities is List) {
        universities = List<Map<String, dynamic>>.from(cachedUniversities);
      }
    } catch (_) {}

    try {
      programs = await _programRepository.getPrograms();
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _users = users;
      _universities = universities;
      _programs = programs;
      _loadedAt = DateTime.now();
      _isLoading = false;
    });
  }

  DateTime get _periodStart {
    final DateTime now = DateTime.now();
    return switch (_selectedPeriod) {
      'هذا الأسبوع' => now.subtract(const Duration(days: 7)),
      'هذا الشهر' => DateTime(now.year, now.month),
      'هذا العام' => DateTime(now.year),
      _ => DateTime.fromMillisecondsSinceEpoch(0),
    };
  }

  DateTime? _parseDate(dynamic value) {
    if (value is DateTime) return value;
    return DateTime.tryParse(value?.toString() ?? '');
  }

  bool _inPeriod(dynamic value) {
    final DateTime? date = _parseDate(value);
    if (date == null) return _selectedPeriod == 'كل الوقت';
    return date.isAfter(_periodStart) || date.isAtSameMomentAs(_periodStart);
  }

  List<Map<String, dynamic>> get _periodUsers {
    return _users.where((Map<String, dynamic> u) {
      return _inPeriod(u['created_at'] ?? u['last_login']);
    }).toList();
  }

  List<Map<String, dynamic>> get _periodUniversities {
    return _universities.where((Map<String, dynamic> u) {
      return _inPeriod(u['created_at'] ?? u['updated_at']);
    }).toList();
  }

  List<ProgramModel> get _periodPrograms {
    return _programs.where((ProgramModel p) {
      return _inPeriod(p.createdAt) || _inPeriod(p.updatedAt);
    }).toList();
  }

  bool get _hasAnyData =>
      _users.isNotEmpty || _universities.isNotEmpty || _programs.isNotEmpty;

  bool get _showUsers =>
      _selectedReportType == 'عام' || _selectedReportType == 'المستخدمين';
  bool get _showUniversities =>
      _selectedReportType == 'عام' || _selectedReportType == 'الجامعات';
  bool get _showPrograms =>
      _selectedReportType == 'عام' || _selectedReportType == 'التخصصات';

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor:
            c.isDark ? c.background : GlassBackground.lightCanvas,
        body: GlassBackground(
          showTopCircle: false,
          child: RefreshIndicator(
          onRefresh: _loadData,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: <Widget>[
              AppSliverPageHeader(
                title: 'التقارير والإحصائيات',
                subtitle: 'مؤشرات محسوبة من البيانات المحفوظة محلياً',
                expandedHeight: 132,
                actions: <Widget>[
                  IconButton(
                    tooltip: 'تحديث',
                    onPressed: _loadData,
                    icon: Icon(Icons.refresh_rounded, color: c.onPrimary),
                  ),
                  IconButton(
                    tooltip: 'مشاركة التقرير',
                    onPressed: _shareSummary,
                    icon: Icon(Icons.ios_share_rounded, color: c.onPrimary),
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                ],
              ),
              SliverToBoxAdapter(
                child: AppPageBody(
                  padding: EdgeInsets.fromLTRB(
                    context.pagePadding.horizontal / 2,
                    AppSpacing.md,
                    context.pagePadding.horizontal / 2,
                    AppSpacing.xxxl,
                  ),
                  child: _isLoading
                      ? const Padding(
                          padding: EdgeInsets.only(top: AppSpacing.huge),
                          child: AppLoadingState(
                            message: 'جارٍ تجهيز التقرير...',
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            _buildFilters(c),
                            const SizedBox(height: AppSpacing.lg),
                            if (!_hasAnyData)
                              _buildNoData(c)
                            else ...<Widget>[
                              _buildStats(c),
                              const SizedBox(height: AppSpacing.xl),
                              _buildTrend(c),
                              const SizedBox(height: AppSpacing.xl),
                              _buildBreakdown(c),
                              if (_showUsers) ...<Widget>[
                                const SizedBox(height: AppSpacing.xl),
                                _buildRecentUsers(c),
                              ],
                              const SizedBox(height: AppSpacing.xl),
                              _buildExport(c),
                            ],
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildFilters(AppColors c) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.tune_rounded, size: 18, color: c.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'نطاق التقرير',
                style: context.textStyles.titleSmall?.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(
                'آخر تحديث ${_time(_loadedAt)}',
                style: context.textStyles.labelSmall?.copyWith(
                  color: c.textHint,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          AdminFilterChips(
            options: _periods,
            selected: _selectedPeriod,
            onSelected: (String value) =>
                setState(() => _selectedPeriod = value),
            scrollable: false,
          ),
          const SizedBox(height: AppSpacing.xs),
          AdminFilterChips(
            options: _reportTypes,
            selected: _selectedReportType,
            onSelected: (String value) =>
                setState(() => _selectedReportType = value),
            scrollable: false,
          ),
        ],
      ),
    );
  }

  String _time(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildStats(AppColors c) {
    final List<Map<String, dynamic>> users = _periodUsers;
    final List<Map<String, dynamic>> universities = _periodUniversities;
    final List<ProgramModel> programs = _periodPrograms;
    final int verified = users
        .where((Map<String, dynamic> u) => u['email_confirmed'] == true)
        .length;
    final int activePrograms =
        programs.where((ProgramModel p) => p.isActive).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const AppSectionHeader(
          title: 'المؤشرات الرئيسية',
          subtitle: 'الأرقام تعكس البيانات المتاحة على هذا الجهاز',
          icon: Icons.insights_rounded,
        ),
        const SizedBox(height: AppSpacing.md),
        AppAdaptiveGrid(
          minItemWidth: 150,
          maxColumns: 4,
          spacing: AppSpacing.sm,
          children: <Widget>[
            if (_showUsers)
              AdminStatCard(
                label: 'المستخدمون',
                value: '${users.length}',
                icon: Icons.group_rounded,
                tone: c.info,
                soft: c.infoSoft,
                helper: 'موثّق: $verified',
                onTap: () => context.push('/admin/users'),
              ),
            if (_showUniversities)
              AdminStatCard(
                label: 'الجامعات',
                value: '${universities.length}',
                icon: Icons.account_balance_rounded,
                tone: c.success,
                soft: c.successSoft,
                helper: 'ضمن الفترة المحددة',
                onTap: () => context.push('/admin/universities'),
              ),
            if (_showPrograms)
              AdminStatCard(
                label: 'التخصصات',
                value: '${programs.length}',
                icon: Icons.menu_book_rounded,
                tone: c.purple,
                soft: c.purpleSoft,
                helper: 'نشط: $activePrograms',
                onTap: () => context.push('/admin/programs'),
              ),
            if (_showUsers)
              AdminStatCard(
                label: 'نسبة التوثيق',
                value: users.isEmpty
                    ? '—'
                    : '${((verified / users.length) * 100).round()}%',
                icon: Icons.verified_user_outlined,
                tone: c.warning,
                soft: c.warningSoft,
                helper: _users.isEmpty ? 'لا توجد بيانات' : 'من المستخدمين',
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildTrend(AppColors c) {
    final List<Map<String, dynamic>> series = _monthlySeries();
    final int max = series.fold<int>(
      0,
      (int value, Map<String, dynamic> item) =>
          (item['value'] as int) > value ? item['value'] as int : value,
    );

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.bar_chart_rounded, size: 20, color: c.primary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'النشاط الشهري',
                  style: context.textStyles.titleMedium?.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              AppBadge(
                label: _selectedPeriod,
                tone: AppBadgeTone.brand,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (max == 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Text(
                'لا تتوفر تواريخ كافية لبناء مخطط شهري موثوق.',
                style: context.textStyles.bodySmall?.copyWith(
                  color: c.textSecondary,
                ),
              ),
            )
          else
            SizedBox(
              height: 150,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: series.asMap().entries.map((entry) {
                  final Map<String, dynamic> item = entry.value;
                  final int value = item['value'] as int;
                  final bool peak = value == max;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: entry.key == 0 ? 0 : 4,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          Text(
                            '$value',
                            style: context.textStyles.labelSmall?.copyWith(
                              color: peak ? c.primaryText : c.textSecondary,
                              fontWeight:
                                  peak ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            height: 96 * (value / max),
                            constraints: const BoxConstraints(minHeight: 4),
                            decoration: BoxDecoration(
                              color: peak
                                  ? c.primary
                                  : c.primary.withValues(alpha: 0.28),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(5),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item['label'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textStyles.labelSmall?.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _monthlySeries() {
    final DateTime now = DateTime.now();
    final List<Map<String, dynamic>> series = <Map<String, dynamic>>[];
    for (int offset = 5; offset >= 0; offset--) {
      final DateTime month = DateTime(now.year, now.month - offset);
      int count = 0;
      if (_showUsers) {
        count += _users.where((Map<String, dynamic> u) {
          final DateTime? created = _parseDate(u['created_at']);
          return created != null &&
              created.year == month.year &&
              created.month == month.month;
        }).length;
      }
      if (_showUniversities) {
        count += _universities.where((Map<String, dynamic> u) {
          final DateTime? created = _parseDate(u['created_at']);
          return created != null &&
              created.year == month.year &&
              created.month == month.month;
        }).length;
      }
      if (_showPrograms) {
        count += _programs.where((ProgramModel p) {
          return (p.createdAt.year == month.year &&
                  p.createdAt.month == month.month) ||
              (p.updatedAt.year == month.year &&
                  p.updatedAt.month == month.month);
        }).length;
      }
      series.add(<String, dynamic>{
        'label': _monthLabel(month.month),
        'value': count,
      });
    }
    return series;
  }

  String _monthLabel(int month) {
    const List<String> months = <String>[
      'ينا',
      'فبر',
      'مار',
      'أبر',
      'ماي',
      'يون',
      'يول',
      'أغس',
      'سبت',
      'أكت',
      'نوف',
      'ديس',
    ];
    return months[(month - 1).clamp(0, 11)];
  }

  Widget _buildBreakdown(AppColors c) {
    final List<Map<String, dynamic>> users = _periodUsers;
    bool isActive(dynamic value) {
      final String status = value?.toString() ?? '';
      return status == 'active' || status == 'نشط';
    }

    final List<Widget> rows = <Widget>[];
    if (_showUsers) {
      final int verified = users
          .where((Map<String, dynamic> u) => u['email_confirmed'] == true)
          .length;
      rows.add(
        _breakdownRow(
          c,
          icon: Icons.verified_user_outlined,
          label: 'مستخدمون موثّقون',
          value: verified,
          total: users.length,
          tone: c.success,
        ),
      );
    }
    if (_showUniversities) {
      final List<Map<String, dynamic>> universities = _periodUniversities;
      rows.add(
        _breakdownRow(
          c,
          icon: Icons.check_circle_outline_rounded,
          label: 'جامعات نشطة',
          value: universities
              .where((Map<String, dynamic> u) => isActive(u['status']))
              .length,
          total: universities.length,
          tone: c.info,
        ),
      );
    }
    if (_showPrograms) {
      final List<ProgramModel> programs = _periodPrograms;
      rows.add(
        _breakdownRow(
          c,
          icon: Icons.menu_book_rounded,
          label: 'تخصصات نشطة',
          value: programs.where((ProgramModel p) => p.isActive).length,
          total: programs.length,
          tone: c.purple,
        ),
      );
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.donut_small_rounded, size: 20, color: c.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'تفصيل الحالة',
                style: context.textStyles.titleMedium?.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ...rows,
        ],
      ),
    );
  }

  Widget _breakdownRow(
    AppColors c, {
    required IconData icon,
    required String label,
    required int value,
    required int total,
    required Color tone,
  }) {
    final double ratio = total == 0 ? 0 : value / total;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 16, color: tone),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: context.textStyles.labelMedium?.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ),
              Text(
                '$value / $total',
                style: context.textStyles.labelMedium?.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 6,
              backgroundColor: c.surfaceAlt,
              valueColor: AlwaysStoppedAnimation<Color>(tone),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentUsers(AppColors c) {
    final List<Map<String, dynamic>> users = List<Map<String, dynamic>>.from(
      _periodUsers,
    );
    users.sort((Map<String, dynamic> a, Map<String, dynamic> b) {
      final DateTime? ad = _parseDate(a['created_at']);
      final DateTime? bd = _parseDate(b['created_at']);
      return (bd ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(
        ad ?? DateTime.fromMillisecondsSinceEpoch(0),
      );
    });
    final List<Map<String, dynamic>> latest = users.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppSectionHeader(
          title: 'أحدث المستخدمين',
          subtitle: 'ضمن الفترة المحددة',
          icon: Icons.people_alt_rounded,
          actionLabel: latest.isEmpty ? null : 'عرض الكل',
          onAction: latest.isEmpty ? null : () => context.push('/admin/users'),
        ),
        const SizedBox(height: AppSpacing.md),
        if (latest.isEmpty)
          AppCard(
            child: Text(
              'لا يوجد مستخدمون ضمن هذه الفترة.',
              style: context.textStyles.bodySmall?.copyWith(
                color: c.textSecondary,
              ),
            ),
          )
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: latest.asMap().entries.map((entry) {
                final Map<String, dynamic> user = entry.value;
                final bool last = entry.key == latest.length - 1;
                final bool verified = user['email_confirmed'] == true;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    border: last
                        ? null
                        : Border(bottom: BorderSide(color: c.divider)),
                  ),
                  child: Row(
                    children: <Widget>[
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: c.primarySoft,
                        child: Icon(
                          Icons.person_rounded,
                          size: 18,
                          color: c.primaryText,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              (user['name'] ?? 'مستخدم').toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textStyles.titleSmall?.copyWith(
                                color: c.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              (user['email'] ?? '').toString(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textStyles.bodySmall?.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AppBadge(
                        label: verified ? 'موثق' : 'غير موثق',
                        tone: verified
                            ? AppBadgeTone.success
                            : AppBadgeTone.warning,
                        dense: true,
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildExport(AppColors c) {
    return AppCard(
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: c.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(Icons.ios_share_rounded, color: c.primary, size: 20),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'مشاركة ملخص التقرير',
                  style: context.textStyles.titleSmall?.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'نص قابل للمشاركة يتضمن المؤشرات الحالية.',
                  style: context.textStyles.bodySmall?.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          AppSecondaryButton(
            label: 'مشاركة',
            icon: Icons.ios_share_rounded,
            fullWidth: false,
            compact: true,
            onPressed: _shareSummary,
          ),
        ],
      ),
    );
  }

  Future<void> _shareSummary() async {
    final StringBuffer buffer = StringBuffer()
      ..writeln('تقرير NextStep AI')
      ..writeln('الفترة: $_selectedPeriod')
      ..writeln('النوع: $_selectedReportType')
      ..writeln('المستخدمون: ${_periodUsers.length}')
      ..writeln(
        'المستخدمون الموثقون: ${_periodUsers.where((Map<String, dynamic> u) => u['email_confirmed'] == true).length}',
      )
      ..writeln('الجامعات: ${_periodUniversities.length}')
      ..writeln('التخصصات: ${_periodPrograms.length}');

    try {
      await SharePlus.instance.share(
        ShareParams(
          text: buffer.toString(),
          subject: 'تقرير NextStep AI',
        ),
      );
    } catch (_) {
      if (mounted) {
        AppSnack.error(context, 'تعذّرت مشاركة التقرير. حاول مرة أخرى.');
      }
    }
  }

  Widget _buildNoData(AppColors c) {
    return AppCard(
      child: Column(
        children: <Widget>[
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: c.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.query_stats_rounded,
              size: 30,
              color: c.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'لا تتوفر بيانات كافية',
            style: context.textStyles.titleMedium?.copyWith(
              color: c.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'ستظهر المؤشرات والتقارير بعد إضافة مستخدمين أو جامعات أو تخصصات.',
            textAlign: TextAlign.center,
            style: context.textStyles.bodySmall?.copyWith(
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            alignment: WrapAlignment.center,
            children: <Widget>[
              AppSecondaryButton(
                label: 'إضافة مستخدم',
                icon: Icons.person_add_alt_1_rounded,
                fullWidth: false,
                compact: true,
                onPressed: () => context.push('/admin/users/add'),
              ),
              AppPrimaryButton(
                label: 'إضافة جامعة',
                icon: Icons.add_business_rounded,
                fullWidth: false,
                compact: true,
                onPressed: () => context.push('/admin/universities/add'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
