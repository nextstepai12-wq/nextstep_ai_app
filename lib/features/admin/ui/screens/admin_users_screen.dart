import 'dart:async';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:nextstep_ai_app/core/helpers/hive_storage.dart';
import 'package:nextstep_ai_app/core/networking/supabase_service.dart';
import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_dialogs.dart';
import 'package:nextstep_ai_app/core/widgets/app_page_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_responsive.dart';
import 'package:nextstep_ai_app/core/widgets/app_snack.dart';
import 'package:nextstep_ai_app/core/widgets/app_states.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';
import 'package:nextstep_ai_app/features/admin/ui/screens/admin_add_user_screen.dart';
import 'package:nextstep_ai_app/features/admin/ui/widgets/admin_widgets.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

enum _SortMode { newest, oldest, nameAsc }

class _AdminUsersScreenState extends State<AdminUsersScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isLoading = true;
  String _searchQuery = '';
  String? _errorMessage;

  String _roleFilter = 'all';
  String _statusFilter = 'all';
  _SortMode _sortMode = _SortMode.newest;
  bool _isTableView = false;

  Timer? _debounce;

  final Set<String> _selectedIds = {};

  int _rowsPerPage = 10;
  int _currentPage = 0;

  List<Map<String, dynamic>> _users = [];

  final TextEditingController _searchController = TextEditingController();

  final List<String> _roleOptions = const ['الكل', 'طلاب', 'جامعات', 'إدارة'];

  String _getRoleLabel(String role) {
    switch (role) {
      case 'student':
        return 'طالب';
      case 'university':
        return 'جامعة';
      case 'admin':
        return 'إدارة';
      default:
        return role;
    }
  }

  String _getRoleFilterValue(String filter) {
    switch (filter) {
      case 'طلاب':
        return 'student';
      case 'جامعات':
        return 'university';
      case 'إدارة':
        return 'admin';
      default:
        return '';
    }
  }

  (Color, Color) _roleColors(BuildContext context, String role) {
    final AppColors c = context.appColors;
    switch (role) {
      case 'student':
        return (c.info, c.infoSoft);
      case 'university':
        return (c.success, c.successSoft);
      case 'admin':
        return (c.purple, c.purpleSoft);
      default:
        return (c.textSecondary, c.surfaceAlt);
    }
  }

  AppBadgeTone _roleTone(String role) {
    switch (role) {
      case 'student':
        return AppBadgeTone.info;
      case 'university':
        return AppBadgeTone.success;
      case 'admin':
        return AppBadgeTone.purple;
      default:
        return AppBadgeTone.neutral;
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case 'student':
        return Icons.school_rounded;
      case 'university':
        return Icons.business_rounded;
      case 'admin':
        return Icons.admin_panel_settings_rounded;
      default:
        return Icons.person_rounded;
    }
  }

  String _formatDate(dynamic date) {
    if (date == null) return '-';
    try {
      if (date is String) {
        try {
          final parsed = DateTime.parse(date);
          return '${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';
        } catch (_) {
          return date.split('T')[0];
        }
      }
      if (date is DateTime) {
        return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      }
      return date.toString().split(' ')[0];
    } catch (_) {
      return '-';
    }
  }

  DateTime? _parseDate(dynamic date) {
    if (date == null) return null;
    try {
      if (date is String) return DateTime.tryParse(date);
      if (date is DateTime) return date;
    } catch (_) {}
    return null;
  }

  List<Map<String, dynamic>> get _filteredUsers {
    var filtered = _users;

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((user) {
        final name = (user['name'] ?? '').toString().toLowerCase();
        final email = (user['email'] ?? '').toString().toLowerCase();
        return name.contains(query) || email.contains(query);
      }).toList();
    }

    if (_roleFilter != 'all') {
      filtered = filtered
          .where((u) => (u['role'] ?? '').toString() == _roleFilter)
          .toList();
    }

    if (_statusFilter != 'all') {
      filtered = filtered.where((u) {
        final verified = u['email_confirmed'] == true;
        return _statusFilter == 'verified' ? verified : !verified;
      }).toList();
    }

    switch (_sortMode) {
      case _SortMode.newest:
        filtered.sort((a, b) {
          final ad = _parseDate(a['created_at']) ??
              DateTime.fromMillisecondsSinceEpoch(0);
          final bd = _parseDate(b['created_at']) ??
              DateTime.fromMillisecondsSinceEpoch(0);
          return bd.compareTo(ad);
        });
        break;
      case _SortMode.oldest:
        filtered.sort((a, b) {
          final ad = _parseDate(a['created_at']) ??
              DateTime.fromMillisecondsSinceEpoch(0);
          final bd = _parseDate(b['created_at']) ??
              DateTime.fromMillisecondsSinceEpoch(0);
          return ad.compareTo(bd);
        });
        break;
      case _SortMode.nameAsc:
        filtered.sort((a, b) => (a['name'] ?? '')
            .toString()
            .toLowerCase()
            .compareTo((b['name'] ?? '').toString().toLowerCase()));
        break;
    }

    return filtered;
  }

  bool get _hasActiveFilters =>
      _searchQuery.isNotEmpty || _roleFilter != 'all' || _statusFilter != 'all';

  void _resetFilters() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _roleFilter = 'all';
      _statusFilter = 'all';
      _sortMode = _SortMode.newest;
      _currentPage = 0;
      _selectedIds.clear();
    });
  }

  Future<void> _loadUsers() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final users = await SupabaseService().getAuthUsers();

      if (users.isNotEmpty) {
        try {
          await HiveStorage.saveData('users_cache', 'users', users);
        } catch (_) {}

        if (mounted) {
          setState(() {
            _users = List<Map<String, dynamic>>.from(users);
            _isLoading = false;
            _errorMessage = null;
            _currentPage = 0;
          });
        }
      } else {
        try {
          final cached = await HiveStorage.getData('users_cache', 'users');
          if (cached != null && (cached as List).isNotEmpty) {
            if (mounted) {
              setState(() {
                _users = List<Map<String, dynamic>>.from(cached);
                _isLoading = false;
                _errorMessage =
                    'غير متصل بالإنترنت - عرض البيانات المخزنة محلياً';
              });
            }
            return;
          }
        } catch (_) {}

        if (mounted) {
          setState(() {
            _users = [];
            _isLoading = false;
            _errorMessage = null;
          });
        }
      }
    } catch (_) {
      try {
        final cached = await HiveStorage.getData('users_cache', 'users');
        if (cached != null && (cached as List).isNotEmpty) {
          if (mounted) {
            setState(() {
              _users = List<Map<String, dynamic>>.from(cached);
              _isLoading = false;
              _errorMessage =
                  'غير متصل بالإنترنت - عرض البيانات المخزنة محلياً';
            });
          }
          return;
        }
      } catch (_) {}

      if (mounted) {
        setState(() {
          _users = [];
          _isLoading = false;
          _errorMessage =
              'تعذّر تحميل المستخدمين. تحقق من الاتصال وحاول مجدداً.';
        });
      }
    }
  }

  Future<void> _refreshUsers() async {
    await _loadUsers();
  }

  Future<void> _goToAddUser() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AdminAddUserScreen(),
      ),
    );

    if (result == true && mounted) {
      AppSnack.success(context, 'تم إضافة المستخدم بنجاح');
      _loadUsers();
    }
  }

  Future<void> _goToEditUser(Map<String, dynamic> user) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdminAddUserScreen(
          isEditing: true,
          userData: user,
        ),
      ),
    );

    if (result == true && mounted) {
      AppSnack.success(context, 'تم تحديث بيانات المستخدم');
      _loadUsers();
    }
  }

  Future<void> _deleteUser(Map<String, dynamic> user) async {
    try {
      await SupabaseService().deleteAuthUser(user['id']);

      final cached = await HiveStorage.getData('users_cache', 'users');
      if (cached != null) {
        final List<Map<String, dynamic>> updatedUsers =
            List<Map<String, dynamic>>.from(cached);
        updatedUsers
            .removeWhere((u) => u['id'].toString() == user['id'].toString());
        await HiveStorage.saveData('users_cache', 'users', updatedUsers);
      }

      setState(() {
        _users.removeWhere((u) => u['id'].toString() == user['id'].toString());
        _selectedIds.remove(user['id'].toString());
      });

      if (mounted) {
        AppSnack.success(context, 'تم حذف المستخدم بنجاح');
      }
    } catch (_) {
      if (mounted) {
        AppSnack.error(context, 'تعذّر حذف المستخدم. حاول مرة أخرى.');
      }
    }
  }

  Future<void> _confirmDeleteUser(Map<String, dynamic> user) async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'حذف المستخدم',
      message:
          'هل أنت متأكد من حذف ${user['name'] ?? ''}؟ هذا الإجراء لا يمكن التراجع عنه.',
      confirmLabel: 'حذف',
      destructive: true,
      icon: Icons.delete_forever_rounded,
    );
    if (confirmed) {
      await _deleteUser(user);
    }
  }

  Future<void> _confirmBulkDelete() async {
    final int count = _selectedIds.length;
    if (count == 0) return;

    final bool confirmed = await showAppConfirmDialog(
      context,
      title: 'حذف $count مستخدم',
      message:
          'سيتم حذف الحسابات المحددة نهائياً. لا يمكن التراجع عن هذا الإجراء.',
      confirmLabel: 'حذف',
      destructive: true,
      icon: Icons.delete_forever_rounded,
    );
    if (!confirmed) return;

    final List<Map<String, dynamic>> targets = _selectedUsers;
    final List<String> failed = <String>[];
    for (final Map<String, dynamic> user in targets) {
      try {
        await SupabaseService().deleteAuthUser(user['id']);
        _users.removeWhere(
          (Map<String, dynamic> u) =>
              u['id'].toString() == user['id'].toString(),
        );
      } catch (_) {
        failed.add((user['name'] ?? user['id']).toString());
      }
    }

    try {
      await HiveStorage.saveData('users_cache', 'users', _users);
    } catch (_) {}

    if (!mounted) return;
    setState(() => _selectedIds.clear());

    if (failed.isEmpty) {
      AppSnack.success(context, 'تم حذف $count مستخدم بنجاح');
    } else {
      AppSnack.error(
        context,
        'تعذّر حذف ${failed.length} من المستخدمين المحددين.',
      );
    }
  }

  void _showExportSheet() {
    final List<Map<String, dynamic>> source =
        _selectedIds.isEmpty ? _filteredUsers : _selectedUsers;
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSheetHeader(
                title: 'تصدير بيانات المستخدمين',
                subtitle: '${source.length} مستخدم في الملف',
                icon: Icons.ios_share_rounded,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppSheetOption(
                icon: Icons.table_view_rounded,
                title: 'تصدير CSV',
                subtitle: 'جدول بيانات قابل للمشاركة',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _shareUsersCsv(source);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> get _selectedUsers => _users
      .where(
          (Map<String, dynamic> u) => _selectedIds.contains(u['id'].toString()))
      .toList();

  Future<void> _shareUsersCsv(List<Map<String, dynamic>> users) async {
    if (users.isEmpty) {
      AppSnack.info(context, 'لا توجد بيانات للتصدير');
      return;
    }

    final StringBuffer buffer =
        StringBuffer('الاسم,البريد الإلكتروني,الدور,موثق,تاريخ الإنشاء\n');
    for (final Map<String, dynamic> user in users) {
      final String name = _csvCell((user['name'] ?? '').toString());
      final String email = _csvCell((user['email'] ?? '').toString());
      final String role =
          _csvCell(_getRoleLabel((user['role'] ?? '').toString()));
      final String verified = user['email_confirmed'] == true ? 'نعم' : 'لا';
      final String date = _csvCell(_formatDate(user['created_at']));
      buffer.writeln('$name,$email,$role,$verified,$date');
    }

    try {
      await SharePlus.instance.share(
        ShareParams(
          text: buffer.toString(),
          subject: 'بيانات المستخدمين - NextStep AI',
        ),
      );
    } catch (_) {
      if (mounted) {
        AppSnack.error(context, 'تعذّر مشاركة الملف. حاول مرة أخرى.');
      }
    }
  }

  String _csvCell(String value) {
    final String cleaned = value.replaceAll('"', '""');
    return '"$cleaned"';
  }

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _loadUsers();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final bool showTable = _isTableView && !context.isCompact;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor:
            c.isDark ? c.background : GlassBackground.lightCanvas,
        body: GlassBackground(
          showTopCircle: false,
          child: _isLoading
              ? const AppLoadingState(message: 'جارٍ تحميل المستخدمين...')
            : FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: RefreshIndicator(
                    onRefresh: _refreshUsers,
                    child: Stack(
                      children: [
                        CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          slivers: [
                            _buildSliverHeader(c),
                            if (_errorMessage != null)
                              SliverToBoxAdapter(
                                child: _buildErrorBanner(c, _errorMessage!),
                              ),
                            SliverToBoxAdapter(child: _buildStatsRow(c)),
                            SliverToBoxAdapter(
                              child: _buildSearchAndFilter(c),
                            ),
                            _filteredUsers.isEmpty
                                ? SliverFillRemaining(
                                    hasScrollBody: false,
                                    child: _buildEmptyState(c),
                                  )
                                : SliverPadding(
                                    padding: EdgeInsets.fromLTRB(
                                      context.pagePadding.horizontal / 2,
                                      AppSpacing.xxs,
                                      context.pagePadding.horizontal / 2,
                                      140,
                                    ),
                                    sliver: showTable
                                        ? _buildTableBody(c)
                                        : _buildCardsBody(c),
                                  ),
                          ],
                        ),
                        if (_selectedIds.isNotEmpty) _buildBulkActionsBar(c),
                      ],
                    ),
                  ),
                ),
              ),
        ),
      ),
    );
  }

  Widget _buildSliverHeader(AppColors c) {
    return AppSliverPageHeader(
      title: 'إدارة المستخدمين',
      subtitle: 'إدارة حسابات الطلاب والجامعات والإدارة',
      expandedHeight: 132,
      actions: [
        IconButton(
          tooltip: 'تصدير',
          icon: Icon(Icons.ios_share_rounded, color: c.onPrimary),
          onPressed: _showExportSheet,
        ),
        IconButton(
          tooltip: 'إضافة مستخدم',
          icon: Icon(Icons.person_add_alt_1_rounded, color: c.onPrimary),
          onPressed: _goToAddUser,
        ),
        IconButton(
          tooltip: 'تحديث',
          icon: Icon(Icons.refresh_rounded, color: c.onPrimary),
          onPressed: _refreshUsers,
        ),
        const SizedBox(width: AppSpacing.xxs),
      ],
    );
  }

  Widget _buildStatsRow(AppColors c) {
    final total = _users.length;
    final verified = _users.where((u) => u['email_confirmed'] == true).length;
    final unverified = total - verified;
    final admins = _users.where((u) => u['role'] == 'admin').length;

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
          _buildStatCard(
            c: c,
            label: 'الإجمالي',
            value: total.toString(),
            icon: Icons.groups_rounded,
            tone: c.info,
            soft: c.infoSoft,
          ),
          _buildStatCard(
            c: c,
            label: 'موثق',
            value: verified.toString(),
            icon: Icons.verified_rounded,
            tone: c.success,
            soft: c.successSoft,
          ),
          _buildStatCard(
            c: c,
            label: 'غير موثق',
            value: unverified.toString(),
            icon: Icons.warning_rounded,
            tone: c.danger,
            soft: c.dangerSoft,
          ),
          _buildStatCard(
            c: c,
            label: 'الإدارة',
            value: admins.toString(),
            icon: Icons.shield_rounded,
            tone: c.purple,
            soft: c.purpleSoft,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required AppColors c,
    required String label,
    required String value,
    required IconData icon,
    required Color tone,
    required Color soft,
  }) {
    return AdminStatCard(
      label: label,
      value: value,
      icon: icon,
      tone: tone,
      soft: soft,
    );
  }

  Widget _buildSearchAndFilter(AppColors c) {
    return AdminContentWidth(
      padding: EdgeInsets.fromLTRB(
        context.pagePadding.horizontal / 2,
        AppSpacing.sm,
        context.pagePadding.horizontal / 2,
        AppSpacing.xxs,
      ),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: (value) {
                _debounce?.cancel();
                _debounce = Timer(const Duration(milliseconds: 300), () {
                  if (mounted) {
                    setState(() {
                      _searchQuery = value;
                      _currentPage = 0;
                    });
                  }
                });
              },
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                hintText: 'بحث بالاسم أو البريد الإلكتروني...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'مسح البحث',
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _debounce?.cancel();
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                            _currentPage = 0;
                          });
                        },
                      )
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: _roleOptions.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: AppSpacing.xs),
                itemBuilder: (context, index) {
                  final filter = _roleOptions[index];
                  final filterValue = _getRoleFilterValue(filter);
                  final isSelected = _roleFilter ==
                      (filterValue.isEmpty ? 'all' : filterValue);
                  return ChoiceChip(
                    label: Text(filter),
                    selected: isSelected,
                    onSelected: (_) => setState(() {
                      _roleFilter = filterValue.isEmpty ? 'all' : filterValue;
                      _currentPage = 0;
                    }),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Expanded(
                  child: _buildDropdown<String>(
                    c: c,
                    value: _statusFilter,
                    items: const [
                      ('all', 'الحالة: الكل'),
                      ('verified', 'الحالة: موثق'),
                      ('unverified', 'الحالة: غير موثق'),
                    ],
                    onChanged: (v) => setState(() {
                      _statusFilter = v;
                      _currentPage = 0;
                    }),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: _buildDropdown<_SortMode>(
                    c: c,
                    value: _sortMode,
                    items: const [
                      (_SortMode.newest, 'الأحدث'),
                      (_SortMode.oldest, 'الأقدم'),
                      (_SortMode.nameAsc, 'الاسم أ-ي'),
                    ],
                    onChanged: (v) => setState(() {
                      _sortMode = v;
                      _currentPage = 0;
                    }),
                  ),
                ),
                if (!context.isCompact) ...<Widget>[
                  const SizedBox(width: AppSpacing.xs),
                  Container(
                    decoration: BoxDecoration(
                      color: c.glassFill,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      border: Border.all(color: c.glassBorder),
                    ),
                    padding: const EdgeInsets.all(2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildViewToggleBtn(
                          c: c,
                          icon: Icons.grid_view_rounded,
                          tooltip: 'عرض بطاقات',
                          selected: !_isTableView,
                          onTap: () => setState(() => _isTableView = false),
                        ),
                        _buildViewToggleBtn(
                          c: c,
                          icon: Icons.table_rows_rounded,
                          tooltip: 'عرض جدول',
                          selected: _isTableView,
                          onTap: () => setState(() => _isTableView = true),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            if (_hasActiveFilters)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: _resetFilters,
                  icon: const Icon(Icons.restart_alt_rounded, size: 18),
                  label: const Text('إعادة تعيين الفلاتر'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required AppColors c,
    required T value,
    required List<(T, String)> items,
    required ValueChanged<T> onChanged,
  }) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: c.glassFill,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: c.glassBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: c.textSecondary,
          ),
          dropdownColor: c.surface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          style: context.textStyles.bodySmall?.copyWith(
            color: c.textPrimary,
            fontWeight: FontWeight.w600,
          ),
          items: items
              .map((item) => DropdownMenuItem<T>(
                    value: item.$1,
                    child: Text(item.$2, overflow: TextOverflow.ellipsis),
                  ))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }

  Widget _buildViewToggleBtn({
    required AppColors c,
    required IconData icon,
    required String tooltip,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      style: IconButton.styleFrom(
        backgroundColor: selected ? c.primarySoft : Colors.transparent,
        foregroundColor: selected ? c.primaryText : c.textSecondary,
        minimumSize: const Size(44, 44),
      ),
      icon: Icon(icon, size: 19),
    );
  }

  List<Map<String, dynamic>> get _pagedUsers {
    final filtered = _filteredUsers;
    final totalPages = (filtered.length / _rowsPerPage)
        .ceil()
        .clamp(1, double.maxFinite.toInt());
    if (_currentPage >= totalPages) _currentPage = totalPages - 1;
    final start = _currentPage * _rowsPerPage;
    return filtered.skip(start).take(_rowsPerPage).toList();
  }

  int get _totalPages => (_filteredUsers.length / _rowsPerPage)
      .ceil()
      .clamp(1, double.maxFinite.toInt());

  Widget _buildCardsBody(AppColors c) {
    final paged = _pagedUsers;
    final start = _currentPage * _rowsPerPage + 1;
    final end = start + paged.length - 1;

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: _buildSelectAllHeader(c, paged)),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => _buildUserCard(c, paged[index]),
            childCount: paged.length,
          ),
        ),
        SliverToBoxAdapter(
          child: _buildPaginationFooter(
            c,
            start,
            end,
            _filteredUsers.length,
          ),
        ),
      ],
    );
  }

  Widget _buildTableBody(AppColors c) {
    final paged = _pagedUsers;
    final start = _currentPage * _rowsPerPage + 1;
    final end = start + paged.length - 1;

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: _buildSelectAllHeader(c, paged)),
        SliverPadding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          sliver: SliverToBoxAdapter(
            child: AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: List.generate(paged.length, (i) {
                  return _buildUserRow(c, paged[i], i == paged.length - 1);
                }),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: _buildPaginationFooter(
            c,
            start,
            end,
            _filteredUsers.length,
          ),
        ),
      ],
    );
  }

  Widget _buildSelectAllHeader(
    AppColors c,
    List<Map<String, dynamic>> paged,
  ) {
    final allSelected = paged.isNotEmpty &&
        paged.every((u) => _selectedIds.contains(u['id'].toString()));
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xxs,
        AppSpacing.xs,
        AppSpacing.xxs,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Checkbox(
            value: allSelected,
            onChanged: (value) {
              setState(() {
                if (value == true) {
                  _selectedIds.addAll(paged.map((u) => u['id'].toString()));
                } else {
                  _selectedIds.removeAll(paged.map((u) => u['id'].toString()));
                }
              });
            },
            activeColor: c.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          Text(
            'تحديد الكل (الصفحة)',
            style: context.textStyles.labelMedium?.copyWith(
              color: c.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Spacer(),
          Text(
            '${_filteredUsers.length} نتيجة',
            style: context.textStyles.labelSmall?.copyWith(
              color: c.textHint,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserRow(
    AppColors c,
    Map<String, dynamic> user,
    bool isLast,
  ) {
    final role = (user['role'] ?? 'student').toString();
    final roleLabel = _getRoleLabel(role);
    final id = user['id'].toString();
    final isSelected = _selectedIds.contains(id);
    final verified = user['email_confirmed'] == true;

    return InkWell(
      onTap: () => _showUserDetails(user),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: isSelected ? c.primarySoft : null,
          border: isLast ? null : Border(bottom: BorderSide(color: c.divider)),
        ),
        child: Row(
          children: [
            Checkbox(
              value: isSelected,
              onChanged: (v) => setState(() {
                v == true ? _selectedIds.add(id) : _selectedIds.remove(id);
              }),
              activeColor: c.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            _buildAvatar(c, user, size: 38),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user['name'] ?? '',
                    style: context.textStyles.titleSmall?.copyWith(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user['email'] ?? '',
                    style: context.textStyles.bodySmall?.copyWith(
                      color: c.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            AppBadge(
              label: roleLabel,
              tone: _roleTone(role),
              icon: _getRoleIcon(role),
              dense: true,
            ),
            const SizedBox(width: AppSpacing.xs),
            AppBadge(
              label: verified ? 'موثق' : 'غير موثق',
              tone: verified ? AppBadgeTone.success : AppBadgeTone.warning,
              showDot: true,
              dense: true,
            ),
            const SizedBox(width: AppSpacing.xs),
            _buildRowActions(c, user),
          ],
        ),
      ),
    );
  }

  Widget _buildRowActions(AppColors c, Map<String, dynamic> user) {
    return AppIconAction(
      icon: Icons.more_horiz_rounded,
      tooltip: 'خيارات المستخدم',
      size: 44,
      onPressed: () => _showUserActions(user),
    );
  }

  void _showUserActions(Map<String, dynamic> user) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSheetHeader(
                title: (user['name'] ?? '').toString(),
                subtitle: (user['email'] ?? '').toString(),
                icon: Icons.person_rounded,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppSheetOption(
                icon: Icons.remove_red_eye_rounded,
                title: 'عرض التفاصيل',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _showUserDetails(user);
                },
              ),
              AppSheetOption(
                icon: Icons.edit_rounded,
                title: 'تعديل',
                onTap: () {
                  Navigator.pop(sheetContext);
                  _goToEditUser(user);
                },
              ),
              AppSheetOption(
                icon: Icons.delete_rounded,
                title: 'حذف',
                destructive: true,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _confirmDeleteUser(user);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserCard(AppColors c, Map<String, dynamic> user) {
    final role = (user['role'] ?? 'student').toString();
    final roleLabel = _getRoleLabel(role);
    final id = user['id'].toString();
    final isSelected = _selectedIds.contains(id);
    final verified = user['email_confirmed'] == true;

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      borderColor: isSelected ? c.primary : null,
      padding: EdgeInsets.zero,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          onTap: () => _showUserDetails(user),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Checkbox(
                      value: isSelected,
                      onChanged: (v) => setState(() {
                        v == true
                            ? _selectedIds.add(id)
                            : _selectedIds.remove(id);
                      }),
                      activeColor: c.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    _buildAvatar(c, user, size: 44),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user['name'] ?? '',
                            style: context.textStyles.titleSmall?.copyWith(
                              color: c.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user['email'] ?? '',
                            style: context.textStyles.bodySmall?.copyWith(
                              color: c.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    _buildRowActions(c, user),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    AppBadge(
                      label: roleLabel,
                      tone: _roleTone(role),
                      icon: _getRoleIcon(role),
                      dense: true,
                    ),
                    AppBadge(
                      label: verified ? 'موثق' : 'غير موثق',
                      tone: verified
                          ? AppBadgeTone.success
                          : AppBadgeTone.warning,
                      showDot: true,
                      dense: true,
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 13,
                          color: c.textHint,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatDate(user['created_at']),
                          style: context.textStyles.labelSmall?.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(
    AppColors c,
    Map<String, dynamic> user, {
    double size = 44,
  }) {
    final role = (user['role'] ?? 'student').toString();
    final (Color roleColor, Color roleSoft) = _roleColors(context, role);
    final name = (user['name'] ?? '').toString().trim();
    final initial = name.isNotEmpty ? name[0] : '?';
    final verified = user['email_confirmed'] == true;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: roleSoft,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              initial,
              style: context.textStyles.titleMedium?.copyWith(
                color: roleColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        PositionedDirectional(
          bottom: -2,
          start: -2,
          child: Container(
            width: size * 0.36,
            height: size * 0.36,
            decoration: BoxDecoration(
              color: verified ? c.success : c.warning,
              shape: BoxShape.circle,
              border: Border.all(color: c.surface, width: 1.5),
            ),
            child: Icon(
              verified ? Icons.check_rounded : Icons.close_rounded,
              size: size * 0.22,
              color: c.onPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaginationFooter(
    AppColors c,
    int start,
    int end,
    int total,
  ) {
    final isFirst = _currentPage == 0;
    final isLast = _currentPage >= _totalPages - 1;

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text.rich(
                TextSpan(
                  text: 'عرض ',
                  style: context.textStyles.bodySmall?.copyWith(
                    color: c.textSecondary,
                  ),
                  children: [
                    TextSpan(
                      text: '$start–$end ',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: c.textPrimary,
                      ),
                    ),
                    const TextSpan(text: 'من '),
                    TextSpan(
                      text: '$total',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: c.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'عدد الصفوف',
                style: context.textStyles.labelSmall?.copyWith(
                  color: c.textHint,
                ),
              ),
            ],
          ),
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            decoration: BoxDecoration(
              color: c.glassFill,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: c.glassBorder),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _rowsPerPage,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: c.textSecondary,
                ),
                dropdownColor: c.surface,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                style: context.textStyles.bodySmall?.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                items: const [10, 25, 50]
                    .map((n) => DropdownMenuItem<int>(
                          value: n,
                          child: Text('$n'),
                        ))
                    .toList(),
                onChanged: (v) {
                  if (v != null) {
                    setState(() {
                      _rowsPerPage = v;
                      _currentPage = 0;
                    });
                  }
                },
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: c.glassFill,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: c.glassBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'الصفحة السابقة',
                  onPressed:
                      isFirst ? null : () => setState(() => _currentPage--),
                  icon: Icon(
                    Icons.chevron_right_rounded,
                    color: isFirst ? c.textHint : c.textPrimary,
                  ),
                ),
                Text(
                  '${_currentPage + 1} / $_totalPages',
                  style: context.textStyles.labelMedium?.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                IconButton(
                  tooltip: 'الصفحة التالية',
                  onPressed:
                      isLast ? null : () => setState(() => _currentPage++),
                  icon: Icon(
                    Icons.chevron_left_rounded,
                    color: isLast ? c.textHint : c.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBulkActionsBar(AppColors c) {
    return Positioned(
      left: AppSpacing.md,
      right: AppSpacing.md,
      bottom: AppSpacing.xl,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutBack,
        builder: (context, t, child) => Transform.translate(
          offset: Offset(0, 40 * (1 - t)),
          child: Opacity(opacity: t.clamp(0.0, 1.0), child: child),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: c.primary,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            boxShadow: AppShadows.floating(c),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: c.accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  '${_selectedIds.length} مستخدم محدد',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.labelLarge?.copyWith(
                    color: c.onPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => _shareUsersCsv(_selectedUsers),
                icon:
                    Icon(Icons.download_rounded, size: 18, color: c.onPrimary),
                label: Text(
                  'تصدير',
                  style: TextStyle(color: c.onPrimary),
                ),
              ),
              TextButton.icon(
                onPressed: _confirmBulkDelete,
                icon: Icon(Icons.delete_rounded, size: 18, color: c.onPrimary),
                label: Text(
                  'حذف',
                  style: TextStyle(color: c.onPrimary),
                ),
              ),
              IconButton(
                tooltip: 'إلغاء التحديد',
                onPressed: () => setState(() => _selectedIds.clear()),
                icon: Icon(Icons.close_rounded, size: 20, color: c.onPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBanner(AppColors c, String message) {
    final isOffline = message.contains('غير متصل');
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: AppNoticeCard(
        message: message,
        title: isOffline ? 'وضع عدم الاتصال' : 'تعذّر تحميل البيانات',
        icon: isOffline ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
        tone: isOffline ? AppNoticeTone.warning : AppNoticeTone.danger,
      ),
    );
  }

  Widget _buildEmptyState(AppColors c) {
    final hasFilters = _hasActiveFilters;
    return AppEmptyState(
      icon: Icons.person_search_rounded,
      title: hasFilters ? 'لا توجد نتائج مطابقة' : 'لا يوجد مستخدمين',
      message: hasFilters
          ? 'جرب تعديل الفلاتر أو البحث بكلمات أخرى'
          : 'أضف مستخدم جديد باستخدام زر الإضافة',
      actionLabel: hasFilters ? 'إعادة تعيين الفلاتر' : null,
      onAction: hasFilters ? _resetFilters : null,
    );
  }

  void _showUserDetails(Map<String, dynamic> user) {
    final role = (user['role'] ?? 'student').toString();
    final verified = user['email_confirmed'] == true;
    final name = (user['name'] ?? '').toString().trim();
    final initial = name.isNotEmpty ? name[0] : '?';
    final (Color roleColor, Color roleSoft) = _roleColors(context, role);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        padding: EdgeInsets.only(
          left: AppSpacing.xl,
          right: AppSpacing.xl,
          top: AppSpacing.xl,
          bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
        ),
        decoration: BoxDecoration(
          color: context.appColors.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: roleSoft,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      initial,
                      style: context.textStyles.headlineSmall?.copyWith(
                        color: roleColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user['name'] ?? '',
                          style: context.textStyles.titleLarge?.copyWith(
                            color: context.appColors.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          user['email'] ?? '',
                          style: context.textStyles.bodySmall?.copyWith(
                            color: context.appColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppBadge(
                    label: verified ? 'موثق' : 'غير موثق',
                    tone:
                        verified ? AppBadgeTone.success : AppBadgeTone.warning,
                    showDot: true,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              _buildDetailRow('الدور', _getRoleLabel(role)),
              _buildDetailRow('البريد الإلكتروني', user['email'] ?? '-'),
              _buildDetailRow('تاريخ الإنشاء', _formatDate(user['created_at'])),
              _buildDetailRow('آخر دخول', _formatDate(user['last_login'])),
              _buildDetailRow('توثيق البريد', verified ? 'نعم' : 'لا'),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: AppSecondaryButton(
                      label: 'إغلاق',
                      compact: true,
                      onPressed: () => Navigator.pop(sheetContext),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppPrimaryButton(
                      label: 'تعديل',
                      icon: Icons.edit_rounded,
                      compact: true,
                      onPressed: () {
                        Navigator.pop(sheetContext);
                        _goToEditUser(user);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    final AppColors c = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: context.textStyles.labelMedium?.copyWith(
                color: c.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : '-',
              style: context.textStyles.bodyMedium?.copyWith(
                color: c.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
