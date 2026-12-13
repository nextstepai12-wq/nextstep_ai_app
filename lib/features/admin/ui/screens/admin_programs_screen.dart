import 'package:flutter/material.dart';

import 'package:nextstep_ai_app/core/helpers/hive_storage.dart';
import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_dialogs.dart';
import 'package:nextstep_ai_app/core/widgets/app_page_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_responsive.dart';
import 'package:nextstep_ai_app/core/widgets/app_search_field.dart';
import 'package:nextstep_ai_app/core/widgets/app_snack.dart';
import 'package:nextstep_ai_app/core/widgets/app_states.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';
import 'package:nextstep_ai_app/features/admin/data/models/program_model.dart';
import 'package:nextstep_ai_app/features/admin/data/repos/program_repository.dart';
import 'package:nextstep_ai_app/features/admin/ui/screens/admin_add_program_screen.dart';
import 'package:nextstep_ai_app/features/admin/ui/widgets/admin_widgets.dart';

class AdminProgramsScreen extends StatefulWidget {
  const AdminProgramsScreen({super.key});

  @override
  State<AdminProgramsScreen> createState() => _AdminProgramsScreenState();
}

class _AdminProgramsScreenState extends State<AdminProgramsScreen> {
  final ProgramRepository _repository = ProgramRepository();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedFilter = 'الكل';
  String? _errorMessage;

  List<ProgramModel> _programs = <ProgramModel>[];
  Map<String, String> _universityNames = <String, String>{};

  static const List<String> _filterOptions = <String>[
    'الكل',
    'نشط',
    'غير نشط',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final List<ProgramModel> programs = await _repository.getPrograms();
      final Map<String, String> names = await _loadUniversityNames();

      if (!mounted) return;
      setState(() {
        _programs = programs;
        _universityNames = names;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _programs = <ProgramModel>[];
        _isLoading = false;
        _errorMessage = 'تعذّر تحميل التخصصات. حاول مرة أخرى.';
      });
    }
  }

  Future<Map<String, String>> _loadUniversityNames() async {
    final Map<String, String> names = <String, String>{};
    try {
      final dynamic cached =
          await HiveStorage.getData('universities_cache', 'universities');
      if (cached is List) {
        for (final dynamic item in cached) {
          if (item is Map) {
            final String id = (item['id'] ?? '').toString();
            final String name = (item['name'] ?? '').toString();
            if (id.isNotEmpty && name.isNotEmpty) names[id] = name;
          }
        }
      }
    } catch (_) {}
    return names;
  }

  String _universityName(ProgramModel program) {
    return _universityNames[program.universityId] ?? 'جامعة غير محددة';
  }

  List<ProgramModel> get _filteredPrograms {
    List<ProgramModel> filtered = _programs;

    if (_searchQuery.trim().isNotEmpty) {
      final String query = _searchQuery.trim().toLowerCase();
      filtered = filtered.where((ProgramModel program) {
        final String name = program.name.toLowerCase();
        final String university = _universityName(program).toLowerCase();
        final String description = program.description.toLowerCase();
        return name.contains(query) ||
            university.contains(query) ||
            description.contains(query);
      }).toList();
    }

    if (_selectedFilter == 'نشط') {
      filtered = filtered.where((ProgramModel p) => p.isActive).toList();
    } else if (_selectedFilter == 'غير نشط') {
      filtered = filtered.where((ProgramModel p) => !p.isActive).toList();
    }

    filtered.sort((ProgramModel a, ProgramModel b) {
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return filtered;
  }

  bool get _hasActiveFilters =>
      _searchQuery.trim().isNotEmpty || _selectedFilter != 'الكل';

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedFilter = 'الكل';
    });
  }

  Future<void> _goToAddProgram() async {
    final bool? result = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => const AdminAddProgramScreen(),
      ),
    );

    if (result == true && mounted) {
      AppSnack.success(context, 'تم إضافة التخصص بنجاح');
      _loadData();
    }
  }

  Future<void> _goToEditProgram(ProgramModel program) async {
    final bool? result = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => AdminAddProgramScreen(
          isEditing: true,
          programData: program,
        ),
      ),
    );

    if (result == true && mounted) {
      AppSnack.success(context, 'تم تحديث بيانات التخصص');
      _loadData();
    }
  }

  Future<void> _confirmDelete(ProgramModel program) async {
    final bool confirmed = await showAppConfirmDialog(
      context,
      title: 'حذف التخصص',
      message: 'هل تريد حذف "${program.name}"؟ لا يمكن التراجع عن هذا الإجراء.',
      confirmLabel: 'حذف',
      destructive: true,
      icon: Icons.delete_forever_rounded,
    );
    if (!confirmed) return;

    try {
      await _repository.deleteProgram(program.id);
      if (!mounted) return;
      setState(() {
        _programs =
            _programs.where((ProgramModel p) => p.id != program.id).toList();
      });
      AppSnack.success(context, 'تم حذف التخصص بنجاح');
    } catch (_) {
      if (mounted) {
        AppSnack.error(context, 'تعذّر حذف التخصص. حاول مرة أخرى.');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final List<ProgramModel> filtered = _filteredPrograms;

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
                title: 'إدارة التخصصات',
                subtitle: 'التخصصات الأكاديمية وحالة تفعيلها',
                expandedHeight: 132,
                actions: <Widget>[
                  IconButton(
                    tooltip: 'إضافة تخصص',
                    onPressed: _goToAddProgram,
                    icon: Icon(Icons.add_rounded, color: c.onPrimary),
                  ),
                  IconButton(
                    tooltip: 'تحديث',
                    onPressed: _loadData,
                    icon: Icon(Icons.refresh_rounded, color: c.onPrimary),
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                ],
              ),
              if (_errorMessage != null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    child: AppNoticeCard(
                      title: 'تعذّر تحميل البيانات',
                      message: _errorMessage!,
                      tone: AppNoticeTone.danger,
                      icon: Icons.error_outline_rounded,
                      action: TextButton(
                        onPressed: _loadData,
                        child: const Text('إعادة المحاولة'),
                      ),
                    ),
                  ),
                ),
              SliverToBoxAdapter(child: _buildStats(c)),
              SliverToBoxAdapter(child: _buildToolbar(c)),
              if (_isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppLoadingState(message: 'جارٍ تحميل التخصصات...'),
                )
              else if (filtered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppEmptyState(
                    icon: Icons.menu_book_outlined,
                    title: _hasActiveFilters
                        ? 'لا توجد نتائج مطابقة'
                        : 'لا توجد تخصصات',
                    message: _hasActiveFilters
                        ? 'جرّب تعديل كلمات البحث أو الفلاتر.'
                        : 'أضف أول تخصص للبدء في إدارته.',
                    actionLabel:
                        _hasActiveFilters ? 'إعادة تعيين' : 'إضافة تخصص',
                    onAction:
                        _hasActiveFilters ? _resetFilters : _goToAddProgram,
                  ),
                )
              else
                SliverToBoxAdapter(
                  child: AppPageBody(
                    padding: EdgeInsets.fromLTRB(
                      context.pagePadding.horizontal / 2,
                      AppSpacing.xs,
                      context.pagePadding.horizontal / 2,
                      AppSpacing.xxxl,
                    ),
                    child: Column(
                      children: filtered
                          .map((ProgramModel p) => _buildCard(c, p))
                          .toList(),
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

  Widget _buildStats(AppColors c) {
    final int total = _programs.length;
    final int active = _programs.where((ProgramModel p) => p.isActive).length;
    final int inactive = total - active;
    final int types = _programs.map((ProgramModel p) => p.type).toSet().length;

    return AdminContentWidth(
      padding: EdgeInsets.fromLTRB(
        context.pagePadding.horizontal / 2,
        AppSpacing.md,
        context.pagePadding.horizontal / 2,
        0,
      ),
      child: AppAdaptiveGrid(
        minItemWidth: 140,
        maxColumns: 4,
        spacing: AppSpacing.xs,
        children: <Widget>[
          AdminStatCard(
            label: 'الإجمالي',
            value: '$total',
            icon: Icons.menu_book_rounded,
            tone: c.info,
            soft: c.infoSoft,
          ),
          AdminStatCard(
            label: 'نشط',
            value: '$active',
            icon: Icons.check_circle_outline_rounded,
            tone: c.success,
            soft: c.successSoft,
          ),
          AdminStatCard(
            label: 'غير نشط',
            value: '$inactive',
            icon: Icons.pause_circle_outline_rounded,
            tone: c.danger,
            soft: c.dangerSoft,
          ),
          AdminStatCard(
            label: 'الأنواع',
            value: '$types',
            icon: Icons.category_outlined,
            tone: c.purple,
            soft: c.purpleSoft,
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar(AppColors c) {
    return AdminToolbar(
      filters: AdminFilterChips(
        options: _filterOptions,
        selected: _selectedFilter,
        onSelected: (String value) => setState(() => _selectedFilter = value),
      ),
      child: AppSearchField(
        controller: _searchController,
        hint: 'بحث بالاسم أو الجامعة...',
        onChanged: (String value) => setState(() => _searchQuery = value),
        onClear: () => setState(() => _searchQuery = ''),
      ),
    );
  }

  Widget _buildCard(AppColors c, ProgramModel program) {
    final (Color tone, Color soft) = program.isActive
        ? (c.success, c.successSoft)
        : (c.danger, c.dangerSoft);

    return AdminListItemCard(
      title: program.name,
      subtitle: _universityName(program),
      icon: Icons.school_rounded,
      tone: tone,
      soft: soft,
      description: program.description.isEmpty ? null : program.description,
      badges: <Widget>[
        AppBadge(
          label: program.isActive ? 'نشط' : 'غير نشط',
          tone: program.isActive ? AppBadgeTone.success : AppBadgeTone.danger,
          showDot: true,
          dense: true,
        ),
        AppBadge(
          label: program.type,
          tone: AppBadgeTone.purple,
          icon: Icons.workspace_premium_outlined,
          dense: true,
        ),
        AppBadge(
          label: '${program.duration} سنوات',
          tone: AppBadgeTone.neutral,
          icon: Icons.schedule_rounded,
          dense: true,
        ),
      ],
      meta: <Widget>[
        AdminMetaText(
          icon: Icons.calendar_today_rounded,
          label: _formatDate(program.updatedAt),
        ),
      ],
      onTap: () => _showDetails(program),
      trailing: AppIconAction(
        icon: Icons.more_horiz_rounded,
        tooltip: 'خيارات التخصص',
        size: 40,
        onPressed: () => _showOptions(program),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  void _showOptions(ProgramModel program) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppSheetHeader(
                title: program.name,
                subtitle: _universityName(program),
                icon: Icons.school_rounded,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppSheetOption(
                icon: Icons.remove_red_eye_rounded,
                title: 'عرض التفاصيل',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showDetails(program);
                },
              ),
              AppSheetOption(
                icon: Icons.edit_rounded,
                title: 'تعديل التخصص',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _goToEditProgram(program);
                },
              ),
              AppSheetOption(
                icon: Icons.delete_rounded,
                title: 'حذف التخصص',
                destructive: true,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _confirmDelete(program);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetails(ProgramModel program) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) => AdminDetailSheet(
        title: program.name,
        subtitle: _universityName(program),
        icon: Icons.school_rounded,
        headerTrailing: AppBadge(
          label: program.isActive ? 'نشط' : 'غير نشط',
          tone: program.isActive ? AppBadgeTone.success : AppBadgeTone.danger,
          showDot: true,
          dense: true,
        ),
        actions: <Widget>[
          AppSecondaryButton(
            label: 'إغلاق',
            fullWidth: false,
            onPressed: () => Navigator.pop(sheetContext),
          ),
          AppPrimaryButton(
            label: 'تعديل',
            icon: Icons.edit_rounded,
            fullWidth: false,
            onPressed: () {
              Navigator.pop(sheetContext);
              _goToEditProgram(program);
            },
          ),
        ],
        children: <Widget>[
          AdminInfoRow(
            label: 'النوع',
            value: program.type,
            icon: Icons.workspace_premium_outlined,
          ),
          AdminInfoRow(
            label: 'المدة',
            value: '${program.duration} سنوات',
            icon: Icons.schedule_rounded,
          ),
          AdminInfoRow(
            label: 'الجامعة',
            value: _universityName(program),
            icon: Icons.account_balance_rounded,
          ),
          AdminInfoRow(
            label: 'تاريخ التحديث',
            value: _formatDate(program.updatedAt),
            icon: Icons.calendar_today_rounded,
          ),
          AdminInfoRow(
            label: 'الوصف',
            value: program.description.isEmpty ? '-' : program.description,
            icon: Icons.notes_rounded,
          ),
        ],
      ),
    );
  }
}
