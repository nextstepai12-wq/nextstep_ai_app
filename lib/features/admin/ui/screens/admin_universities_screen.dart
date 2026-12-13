import 'package:flutter/material.dart';

import 'package:nextstep_ai_app/core/helpers/hive_storage.dart';
import 'package:nextstep_ai_app/core/networking/supabase_service.dart';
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
import 'package:nextstep_ai_app/features/admin/ui/screens/admin_add_university_screen.dart';
import 'package:nextstep_ai_app/features/admin/ui/widgets/admin_widgets.dart';

class AdminUniversitiesScreen extends StatefulWidget {
  const AdminUniversitiesScreen({super.key});

  @override
  State<AdminUniversitiesScreen> createState() =>
      _AdminUniversitiesScreenState();
}

class _AdminUniversitiesScreenState extends State<AdminUniversitiesScreen> {
  final SupabaseService _supabase = SupabaseService();
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedFilter = 'الكل';
  String? _errorMessage;

  List<Map<String, dynamic>> _universities = <Map<String, dynamic>>[];

  static const List<String> _filterOptions = <String>[
    'الكل',
    'نشط',
    'قيد الانتظار',
    'محظور',
  ];

  String _statusLabel(String? status) {
    return switch (status) {
      'active' => 'نشط',
      'pending' => 'قيد الانتظار',
      'inactive' => 'محظور',
      'blocked' => 'محظور',
      _ => status == null || status.isEmpty ? 'نشط' : status,
    };
  }

  (Color, Color) _statusTone(AppColors c, String? status) {
    return switch (status) {
      'active' => (c.success, c.successSoft),
      'pending' => (c.warning, c.warningSoft),
      'inactive' || 'blocked' => (c.danger, c.dangerSoft),
      _ => (c.success, c.successSoft),
    };
  }

  AppBadgeTone _statusBadgeTone(String? status) {
    return switch (status) {
      'active' => AppBadgeTone.success,
      'pending' => AppBadgeTone.warning,
      'inactive' || 'blocked' => AppBadgeTone.danger,
      _ => AppBadgeTone.neutral,
    };
  }

  String _formatDate(dynamic date) {
    if (date == null) return '-';
    try {
      if (date is String) {
        final DateTime? parsed = DateTime.tryParse(date);
        if (parsed != null) {
          return '${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';
        }
        return date.split('T')[0];
      }
      if (date is DateTime) {
        return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      }
      return date.toString().split(' ')[0];
    } catch (_) {
      return '-';
    }
  }

  List<Map<String, dynamic>> get _filteredUniversities {
    List<Map<String, dynamic>> filtered = _universities;

    if (_searchQuery.trim().isNotEmpty) {
      final String query = _searchQuery.trim().toLowerCase();
      filtered = filtered.where((Map<String, dynamic> uni) {
        final String name = (uni['name'] ?? '').toString().toLowerCase();
        final String location =
            (uni['location'] ?? '').toString().toLowerCase();
        final String description =
            (uni['description'] ?? '').toString().toLowerCase();
        return name.contains(query) ||
            location.contains(query) ||
            description.contains(query);
      }).toList();
    }

    if (_selectedFilter != 'الكل') {
      filtered = filtered.where((Map<String, dynamic> uni) {
        final String status = (uni['status'] ?? 'active').toString();
        return _statusLabel(status) == _selectedFilter ||
            status == _selectedFilter;
      }).toList();
    }

    return filtered;
  }

  bool get _hasActiveFilters =>
      _searchQuery.trim().isNotEmpty || _selectedFilter != 'الكل';

  Future<void> _loadUniversities() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final dynamic response =
          await _supabase.client.from('universities').select('*').order('name');

      if (response is List && response.isNotEmpty) {
        final List<Map<String, dynamic>> universities =
            List<Map<String, dynamic>>.from(response);

        try {
          await HiveStorage.saveData(
            'universities_cache',
            'universities',
            universities,
          );
        } catch (_) {}

        if (mounted) {
          setState(() {
            _universities = universities;
            _isLoading = false;
          });
        }
        return;
      }

      final List<Map<String, dynamic>>? cached = await _loadCached();
      if (!mounted) return;
      setState(() {
        _universities = cached ?? <Map<String, dynamic>>[];
        _isLoading = false;
        if (cached != null) {
          _errorMessage = 'غير متصل بالإنترنت - عرض البيانات المخزنة محلياً';
        }
      });
    } catch (e) {
      final List<Map<String, dynamic>>? cached = await _loadCached();
      if (!mounted) return;
      setState(() {
        _universities = cached ?? <Map<String, dynamic>>[];
        _isLoading = false;
        _errorMessage = cached != null
            ? 'غير متصل بالإنترنت - عرض البيانات المخزنة محلياً'
            : 'تعذّر تحميل الجامعات. تحقق من الاتصال وحاول مجدداً.';
      });
    }
  }

  Future<List<Map<String, dynamic>>?> _loadCached() async {
    try {
      final dynamic cached =
          await HiveStorage.getData('universities_cache', 'universities');
      if (cached is List && cached.isNotEmpty) {
        return List<Map<String, dynamic>>.from(cached);
      }
    } catch (_) {}
    return null;
  }

  Future<void> _goToAddUniversity() async {
    final bool? result = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => const AdminAddUniversityScreen(),
      ),
    );

    if (result == true && mounted) {
      AppSnack.success(context, 'تم إضافة الجامعة بنجاح');
      _loadUniversities();
    }
  }

  Future<void> _goToEditUniversity(Map<String, dynamic> university) async {
    final bool? result = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => AdminAddUniversityScreen(
          isEditing: true,
          universityData: university,
        ),
      ),
    );

    if (result == true && mounted) {
      AppSnack.success(context, 'تم تحديث بيانات الجامعة');
      _loadUniversities();
    }
  }

  Future<void> _deleteUniversity(Map<String, dynamic> university) async {
    try {
      await _supabase.client
          .from('universities')
          .delete()
          .eq('id', university['id']);

      try {
        final dynamic cached =
            await HiveStorage.getData('universities_cache', 'universities');
        if (cached is List) {
          final List<Map<String, dynamic>> updated =
              List<Map<String, dynamic>>.from(cached);
          updated.removeWhere(
            (Map<String, dynamic> u) =>
                u['id'].toString() == university['id'].toString(),
          );
          await HiveStorage.saveData(
            'universities_cache',
            'universities',
            updated,
          );
        }
      } catch (_) {}

      if (!mounted) return;
      setState(() {
        _universities.removeWhere(
          (Map<String, dynamic> u) =>
              u['id'].toString() == university['id'].toString(),
        );
      });
      AppSnack.success(context, 'تم حذف الجامعة بنجاح');
    } catch (_) {
      if (mounted) {
        AppSnack.error(context, 'تعذّر حذف الجامعة. حاول مرة أخرى.');
      }
    }
  }

  Future<void> _confirmDelete(Map<String, dynamic> university) async {
    final bool confirmed = await showAppConfirmDialog(
      context,
      title: 'حذف الجامعة',
      message:
          'هل تريد حذف "${university['name'] ?? ''}"؟ لا يمكن التراجع عن هذا الإجراء.',
      confirmLabel: 'حذف',
      destructive: true,
      icon: Icons.delete_forever_rounded,
    );
    if (confirmed) await _deleteUniversity(university);
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedFilter = 'الكل';
    });
  }

  @override
  void initState() {
    super.initState();
    _loadUniversities();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final List<Map<String, dynamic>> filtered = _filteredUniversities;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor:
            c.isDark ? c.background : GlassBackground.lightCanvas,
        body: GlassBackground(
          showTopCircle: false,
          child: RefreshIndicator(
          onRefresh: _loadUniversities,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: <Widget>[
              AppSliverPageHeader(
                title: 'إدارة الجامعات',
                subtitle: 'مراجعة الجامعات وحالة الاعتماد',
                expandedHeight: 132,
                actions: <Widget>[
                  IconButton(
                    tooltip: 'إضافة جامعة',
                    onPressed: _goToAddUniversity,
                    icon: Icon(Icons.add_business_rounded, color: c.onPrimary),
                  ),
                  IconButton(
                    tooltip: 'تحديث',
                    onPressed: _loadUniversities,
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
                      title: _errorMessage!.contains('غير متصل')
                          ? 'وضع عدم الاتصال'
                          : 'تعذّر تحميل البيانات',
                      message: _errorMessage!,
                      icon: _errorMessage!.contains('غير متصل')
                          ? Icons.wifi_off_rounded
                          : Icons.error_outline_rounded,
                      tone: _errorMessage!.contains('غير متصل')
                          ? AppNoticeTone.warning
                          : AppNoticeTone.danger,
                      action: TextButton(
                        onPressed: _loadUniversities,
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
                  child: AppLoadingState(message: 'جارٍ تحميل الجامعات...'),
                )
              else if (filtered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppEmptyState(
                    icon: Icons.account_balance_outlined,
                    title: _hasActiveFilters
                        ? 'لا توجد نتائج مطابقة'
                        : 'لا توجد جامعات',
                    message: _hasActiveFilters
                        ? 'جرّب تعديل كلمات البحث أو الفلاتر.'
                        : 'أضف أول جامعة للبدء في إدارة بياناتها.',
                    actionLabel:
                        _hasActiveFilters ? 'إعادة تعيين' : 'إضافة جامعة',
                    onAction:
                        _hasActiveFilters ? _resetFilters : _goToAddUniversity,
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
                          .map((Map<String, dynamic> uni) => _buildCard(c, uni))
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
    final int total = _universities.length;
    final int active = _universities.where((Map<String, dynamic> u) {
      return _statusLabel((u['status'] ?? 'active').toString()) == 'نشط';
    }).length;
    final int pending = _universities.where((Map<String, dynamic> u) {
      return _statusLabel((u['status'] ?? '').toString()) == 'قيد الانتظار';
    }).length;
    final int blocked = _universities.where((Map<String, dynamic> u) {
      return _statusLabel((u['status'] ?? '').toString()) == 'محظور';
    }).length;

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
            icon: Icons.account_balance_rounded,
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
            label: 'قيد الانتظار',
            value: '$pending',
            icon: Icons.hourglass_top_rounded,
            tone: c.warning,
            soft: c.warningSoft,
          ),
          AdminStatCard(
            label: 'محظور',
            value: '$blocked',
            icon: Icons.block_rounded,
            tone: c.danger,
            soft: c.dangerSoft,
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
        hint: 'بحث بالاسم أو الموقع...',
        onChanged: (String value) => setState(() => _searchQuery = value),
        onClear: () => setState(() => _searchQuery = ''),
      ),
    );
  }

  Widget _buildCard(AppColors c, Map<String, dynamic> university) {
    final String status = (university['status'] ?? 'active').toString();
    final (Color tone, Color soft) = _statusTone(c, status);
    final int students = _asInt(university['students_count']);
    final int programs = _asInt(university['programs_count']);
    final String location = (university['location'] ?? '').toString();
    final String description = (university['description'] ?? '').toString();
    final String email = (university['email'] ?? '').toString();
    final String phone = (university['phone'] ?? '').toString();

    return AdminListItemCard(
      title: (university['name'] ?? 'جامعة').toString(),
      subtitle: location.isEmpty ? 'لا يوجد موقع مسجّل' : location,
      icon: Icons.account_balance_rounded,
      tone: tone,
      soft: soft,
      description: description.isEmpty ? null : description,
      badges: <Widget>[
        AppBadge(
          label: _statusLabel(status),
          tone: _statusBadgeTone(status),
          showDot: true,
          dense: true,
        ),
        AppBadge(
          label: '$programs تخصص',
          tone: AppBadgeTone.info,
          icon: Icons.menu_book_rounded,
          dense: true,
        ),
        AppBadge(
          label: '$students طالب',
          tone: AppBadgeTone.neutral,
          icon: Icons.groups_rounded,
          dense: true,
        ),
      ],
      meta: <Widget>[
        if (email.isNotEmpty)
          AdminMetaText(icon: Icons.mail_outline_rounded, label: email),
        if (phone.isNotEmpty)
          AdminMetaText(icon: Icons.call_outlined, label: phone),
        AdminMetaText(
          icon: Icons.calendar_today_rounded,
          label: _formatDate(university['created_at']),
        ),
      ],
      onTap: () => _showDetails(university),
      trailing: AppIconAction(
        icon: Icons.more_horiz_rounded,
        tooltip: 'خيارات الجامعة',
        size: 40,
        onPressed: () => _showOptions(university),
      ),
    );
  }

  int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  void _showOptions(Map<String, dynamic> university) {
    showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppSheetHeader(
                title: (university['name'] ?? '').toString(),
                subtitle: (university['location'] ?? '').toString(),
                icon: Icons.account_balance_rounded,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppSheetOption(
                icon: Icons.remove_red_eye_rounded,
                title: 'عرض التفاصيل',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showDetails(university);
                },
              ),
              AppSheetOption(
                icon: Icons.edit_rounded,
                title: 'تعديل البيانات',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _goToEditUniversity(university);
                },
              ),
              AppSheetOption(
                icon: Icons.delete_rounded,
                title: 'حذف الجامعة',
                destructive: true,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _confirmDelete(university);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetails(Map<String, dynamic> university) {
    final String status = (university['status'] ?? 'active').toString();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) => AdminDetailSheet(
        title: (university['name'] ?? 'جامعة').toString(),
        subtitle: (university['location'] ?? '').toString(),
        icon: Icons.account_balance_rounded,
        headerTrailing: AppBadge(
          label: _statusLabel(status),
          tone: _statusBadgeTone(status),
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
              _goToEditUniversity(university);
            },
          ),
        ],
        children: <Widget>[
          AdminInfoRow(
            label: 'الوصف',
            value: (university['description'] ?? '-').toString(),
            icon: Icons.notes_rounded,
          ),
          AdminInfoRow(
            label: 'الموقع',
            value: (university['location'] ?? '-').toString(),
            icon: Icons.location_on_outlined,
          ),
          AdminInfoRow(
            label: 'البريد الإلكتروني',
            value: (university['email'] ?? '-').toString(),
            icon: Icons.mail_outline_rounded,
          ),
          AdminInfoRow(
            label: 'الهاتف',
            value: (university['phone'] ?? '-').toString(),
            icon: Icons.call_outlined,
          ),
          AdminInfoRow(
            label: 'الموقع الإلكتروني',
            value: (university['website_url'] ?? university['website'] ?? '-')
                .toString(),
            icon: Icons.language_rounded,
          ),
          AdminInfoRow(
            label: 'عدد الطلاب',
            value: _asInt(university['students_count']).toString(),
            icon: Icons.groups_rounded,
          ),
          AdminInfoRow(
            label: 'عدد التخصصات',
            value: _asInt(university['programs_count']).toString(),
            icon: Icons.menu_book_rounded,
          ),
          AdminInfoRow(
            label: 'تاريخ الإنشاء',
            value: _formatDate(university['created_at']),
            icon: Icons.calendar_today_rounded,
          ),
        ],
      ),
    );
  }
}
