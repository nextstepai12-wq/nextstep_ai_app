import 'package:flutter/material.dart';

import 'package:nextstep_ai_app/core/helpers/hive_storage.dart';
import 'package:nextstep_ai_app/core/networking/supabase_service.dart';
import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_page_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_responsive.dart';
import 'package:nextstep_ai_app/core/widgets/app_section_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_states.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';
import 'package:nextstep_ai_app/features/admin/ui/widgets/admin_widgets.dart';

class AdminLlmUsageScreen extends StatefulWidget {
  const AdminLlmUsageScreen({super.key});

  @override
  State<AdminLlmUsageScreen> createState() => _AdminLlmUsageScreenState();
}

class _AdminLlmUsageScreenState extends State<AdminLlmUsageScreen> {
  final SupabaseService _supabase = SupabaseService();

  bool _isLoading = true;
  String? _errorMessage;
  String _selectedPeriod = 'اليوم';

  int _totalCalls = 0;
  double _estimatedCost = 0.0;
  int _callsToday = 0;
  int _callsThisMonth = 0;
  int _dailyLimit = 1000;
  int _monthlyLimit = 30000;

  List<Map<String, dynamic>> _chartData = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _recentQueries = <Map<String, dynamic>>[];
  DateTime _loadedAt = DateTime.now();

  static const List<String> _periods = <String>[
    'اليوم',
    'هذا الأسبوع',
    'هذا الشهر',
  ];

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
      final Map<String, dynamic> usage = await HiveStorage.getLlmUsage();
      final List<Map<String, dynamic>> logs = await _supabase.getLlmUsageLogs();

      final dynamic rawChart = usage['chart_data'] ?? usage['chart'];
      final dynamic rawQueries = usage['recent_queries'] ?? usage['queries'];

      if (!mounted) return;
      setState(() {
        _totalCalls = _asInt(usage['total_calls']) ?? 0;
        final dynamic cost = usage['estimated_cost'];
        _estimatedCost = cost is num ? cost.toDouble() : 0;
        _callsToday = _asInt(usage['calls_today']) ?? 0;
        _callsThisMonth = _asInt(usage['calls_this_month']) ?? 0;
        _dailyLimit = _asInt(usage['daily_limit']) ?? 1000;
        _monthlyLimit = _asInt(usage['monthly_limit']) ?? 30000;
        _chartData = rawChart is List
            ? List<Map<String, dynamic>>.from(rawChart)
            : <Map<String, dynamic>>[];
        _recentQueries = rawQueries is List
            ? List<Map<String, dynamic>>.from(rawQueries)
            : logs;
        _loadedAt = DateTime.now();
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'تعذّر تحميل سجلات الاستخدام. حاول مرة أخرى.';
      });
    }
  }

  int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  double? _asDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  bool get _hasUsageData =>
      _totalCalls > 0 || _callsToday > 0 || _callsThisMonth > 0;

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
                title: 'استخدام الذكاء الاصطناعي',
                subtitle: 'سجلات الاستخدام المحفوظة على هذا الجهاز',
                expandedHeight: 132,
                actions: <Widget>[
                  IconButton(
                    tooltip: 'تحديث',
                    onPressed: _loadData,
                    icon: Icon(Icons.refresh_rounded, color: c.onPrimary),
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
                            message: 'جارٍ تحميل سجلات الاستخدام...',
                          ),
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            if (_errorMessage != null) ...<Widget>[
                              AppNoticeCard(
                                title: 'تعذّر تحميل السجلات',
                                message: _errorMessage!,
                                tone: AppNoticeTone.danger,
                                icon: Icons.error_outline_rounded,
                                action: TextButton(
                                  onPressed: _loadData,
                                  child: const Text('إعادة المحاولة'),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            const AppNoticeCard(
                              title: 'مصدر البيانات',
                              message:
                                  'تُعرض هنا السجلات المتاحة للتطبيق فقط. لا يتم توليد أرقام تقديرية عند غياب البيانات.',
                              tone: AppNoticeTone.info,
                              icon: Icons.info_outline_rounded,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _buildPeriodFilter(c),
                            const SizedBox(height: AppSpacing.xl),
                            _buildStats(c),
                            const SizedBox(height: AppSpacing.xl),
                            _buildChart(c),
                            const SizedBox(height: AppSpacing.xl),
                            _buildLimits(c),
                            const SizedBox(height: AppSpacing.xl),
                            _buildRecentQueries(c),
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

  Widget _buildPeriodFilter(AppColors c) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.tune_rounded, size: 18, color: c.primary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'الفترة',
                  style: context.textStyles.titleSmall?.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                'آخر تحديث ${_loadedAt.hour.toString().padLeft(2, '0')}:${_loadedAt.minute.toString().padLeft(2, '0')}',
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
        ],
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredQueries {
    if (_selectedPeriod == 'هذا الشهر' || _selectedPeriod == 'هذا الأسبوع') {
      final DateTime now = DateTime.now();
      final DateTime start = _selectedPeriod == 'هذا الشهر'
          ? DateTime(now.year, now.month)
          : now.subtract(const Duration(days: 7));
      return _recentQueries.where((Map<String, dynamic> query) {
        final DateTime? date = DateTime.tryParse(
          (query['created_at'] ?? query['time'] ?? '').toString(),
        );
        return date == null || date.isAfter(start);
      }).toList();
    }
    return _recentQueries;
  }

  Widget _buildStats(AppColors c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const AppSectionHeader(
          title: 'المؤشرات',
          subtitle: 'الاستخدام المسجّل فقط',
          icon: Icons.memory_rounded,
        ),
        const SizedBox(height: AppSpacing.md),
        AppAdaptiveGrid(
          minItemWidth: 150,
          maxColumns: 4,
          spacing: AppSpacing.sm,
          children: <Widget>[
            AdminStatCard(
              label: 'إجمالي الاستدعاءات',
              value: _hasUsageData ? '$_totalCalls' : '—',
              icon: Icons.api_rounded,
              tone: c.info,
              soft: c.infoSoft,
              helper: _hasUsageData ? null : 'لا توجد سجلات',
            ),
            AdminStatCard(
              label: 'التكلفة التقديرية',
              value: _hasUsageData
                  ? '\$${_estimatedCost.toStringAsFixed(2)}'
                  : '—',
              icon: Icons.payments_outlined,
              tone: c.warning,
              soft: c.warningSoft,
            ),
            AdminStatCard(
              label: 'استدعاءات اليوم',
              value: '$_callsToday',
              icon: Icons.today_rounded,
              tone: c.success,
              soft: c.successSoft,
            ),
            AdminStatCard(
              label: 'استدعاءات الشهر',
              value: '$_callsThisMonth',
              icon: Icons.calendar_month_rounded,
              tone: c.purple,
              soft: c.purpleSoft,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildChart(AppColors c) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.show_chart_rounded, size: 20, color: c.primary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'الاستخدام اليومي',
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
          if (_chartData.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.insert_chart_outlined_rounded,
                    size: 20,
                    color: c.textHint,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      'لا تتوفر بيانات مخطط لهذه الفترة.',
                      style: context.textStyles.bodySmall?.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            _buildBars(c),
        ],
      ),
    );
  }

  Widget _buildBars(AppColors c) {
    final List<int> values = _chartData.map((Map<String, dynamic> item) {
      return _asInt(item['calls'] ?? item['value']) ?? 0;
    }).toList();
    final int max = values.fold<int>(
      0,
      (int maxValue, int value) => value > maxValue ? value : maxValue,
    );

    return SizedBox(
      height: 160,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: _chartData.asMap().entries.map((entry) {
          final Map<String, dynamic> item = entry.value;
          final int value = values[entry.key];
          final bool peak = value == max && max > 0;
          final String label =
              (item['day'] ?? item['label'] ?? '${entry.key + 1}').toString();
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
                      fontWeight: peak ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: max == 0 ? 4 : 100 * (value / max),
                    constraints: const BoxConstraints(minHeight: 4),
                    decoration: BoxDecoration(
                      color:
                          peak ? c.primary : c.primary.withValues(alpha: 0.28),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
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
    );
  }

  Widget _buildLimits(AppColors c) {
    final double dailyRatio =
        _dailyLimit == 0 ? 0 : (_callsToday / _dailyLimit).clamp(0, 1);
    final double monthlyRatio =
        _monthlyLimit == 0 ? 0 : (_callsThisMonth / _monthlyLimit).clamp(0, 1);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.speed_rounded, size: 20, color: c.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'حدود الاستخدام',
                style: context.textStyles.titleMedium?.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _limitRow(
            c,
            label: 'الحد اليومي',
            value: '$_callsToday / $_dailyLimit',
            ratio: dailyRatio,
            warning: dailyRatio >= 0.8,
          ),
          const SizedBox(height: AppSpacing.md),
          _limitRow(
            c,
            label: 'الحد الشهري',
            value: '$_callsThisMonth / $_monthlyLimit',
            ratio: monthlyRatio,
            warning: monthlyRatio >= 0.8,
          ),
        ],
      ),
    );
  }

  Widget _limitRow(
    AppColors c, {
    required String label,
    required String value,
    required double ratio,
    required bool warning,
  }) {
    final Color tone = warning ? c.danger : c.success;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: context.textStyles.labelMedium?.copyWith(
                  color: c.textSecondary,
                ),
              ),
            ),
            Text(
              value,
              style: context.textStyles.labelMedium?.copyWith(
                color: warning ? c.danger : c.textPrimary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            value: ratio.toDouble(),
            minHeight: 6,
            backgroundColor: c.surfaceAlt,
            valueColor: AlwaysStoppedAnimation<Color>(tone),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentQueries(AppColors c) {
    final List<Map<String, dynamic>> queries = _filteredQueries;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const AppSectionHeader(
          title: 'أحدث الاستعلامات',
          subtitle: 'سجلات محفوظة على الجهاز',
          icon: Icons.history_rounded,
        ),
        const SizedBox(height: AppSpacing.md),
        if (queries.isEmpty)
          AppCard(
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.forum_outlined,
                  size: 20,
                  color: c.textHint,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'لا توجد استعلامات مسجّلة بعد. ستظهر هنا عند توفر سجلات استخدام.',
                    style: context.textStyles.bodySmall?.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ...queries.take(8).map(
                (Map<String, dynamic> query) => _queryCard(c, query),
              ),
      ],
    );
  }

  Widget _queryCard(AppColors c, Map<String, dynamic> query) {
    final String user =
        (query['user'] ?? query['user_name'] ?? 'مستخدم').toString();
    final String email = (query['email'] ?? '').toString();
    final String text = (query['query'] ?? query['prompt'] ?? '').toString();
    final int tokens = _asInt(query['tokens']) ?? 0;
    final double? cost = _asDouble(query['cost']);
    final String time = (query['time'] ?? query['created_at'] ?? '').toString();

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              CircleAvatar(
                radius: 18,
                backgroundColor: c.primarySoft,
                child: Text(
                  user.isEmpty ? '؟' : user.substring(0, 1),
                  style: context.textStyles.labelMedium?.copyWith(
                    color: c.primaryText,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      user,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.titleSmall?.copyWith(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (email.isNotEmpty)
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.bodySmall?.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (time.isNotEmpty)
                Text(
                  time,
                  style: context.textStyles.labelSmall?.copyWith(
                    color: c.textHint,
                  ),
                ),
            ],
          ),
          if (text.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.xs),
            Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.bodySmall?.copyWith(
                color: c.textPrimary,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            children: <Widget>[
              if (tokens > 0)
                AppBadge(
                  label: '$tokens رمز',
                  tone: AppBadgeTone.info,
                  dense: true,
                ),
              if (cost != null)
                AppBadge(
                  label: '\$${cost.toStringAsFixed(3)}',
                  tone: AppBadgeTone.warning,
                  dense: true,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
