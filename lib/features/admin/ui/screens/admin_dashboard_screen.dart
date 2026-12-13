import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nextstep_ai_app/core/helpers/hive_storage.dart';
import 'package:nextstep_ai_app/core/helpers/token_manager.dart';
import 'package:nextstep_ai_app/core/networking/supabase_service.dart';
import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_drawer.dart';
import 'package:nextstep_ai_app/core/widgets/app_responsive.dart';
import 'package:nextstep_ai_app/core/widgets/app_section_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_states.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';
import 'package:nextstep_ai_app/core/widgets/glass_surface.dart';
import 'package:nextstep_ai_app/features/admin/data/models/program_model.dart';
import 'package:nextstep_ai_app/features/admin/data/repos/program_repository.dart';
import 'package:nextstep_ai_app/features/admin/ui/widgets/admin_widgets.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final SupabaseService _supabase = SupabaseService();
  final ProgramRepository _programRepository = ProgramRepository();

  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;
  int _unreadNotifications = 0;

  String _adminName = 'مدير النظام';
  String _adminEmail = '';

  List<Map<String, dynamic>> _users = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> _universities = <Map<String, dynamic>>[];
  List<ProgramModel> _programs = <ProgramModel>[];
  Map<String, dynamic> _remoteStats = <String, dynamic>{};
  DateTime? _lastUpdated;

  static const List<_QuickAction> _quickActions = <_QuickAction>[
    _QuickAction(
      icon: Icons.person_add_alt_1_rounded,
      label: 'إضافة مستخدم',
      route: '/admin/users/add',
      toneIndex: 0,
    ),
    _QuickAction(
      icon: Icons.add_business_rounded,
      label: 'إضافة جامعة',
      route: '/admin/universities/add',
      toneIndex: 1,
    ),
    _QuickAction(
      icon: Icons.post_add_rounded,
      label: 'إضافة تخصص',
      route: '/admin/programs/add',
      toneIndex: 2,
    ),
    _QuickAction(
      icon: Icons.campaign_rounded,
      label: 'الإشعارات',
      route: '/admin/notifications',
      toneIndex: 3,
    ),
    _QuickAction(
      icon: Icons.bar_chart_rounded,
      label: 'التقارير',
      route: '/admin/reports',
      toneIndex: 4,
    ),
    _QuickAction(
      icon: Icons.settings_rounded,
      label: 'الإعدادات',
      route: '/admin/settings',
      toneIndex: 5,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadAdminData();
    _loadUnreadNotifications();
  }

  Future<void> _loadAdminData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _hasError = false;
      _errorMessage = null;
    });

    try {
      String name = _adminName;
      String email = _adminEmail;

      final Map<String, dynamic> cachedData = await TokenManager.getUserData();
      final String? cachedName = cachedData['name'] as String?;
      final String? cachedEmail = cachedData['email'] as String?;
      if (cachedName != null && cachedName.trim().isNotEmpty) {
        name = cachedName;
      }
      if (cachedEmail != null) email = cachedEmail;

      try {
        final user = _supabase.currentUser;
        if (user != null) {
          final userData = await _supabase.getUser(user.id);
          if (userData != null && userData.displayName.trim().isNotEmpty) {
            name = userData.displayName;
          }
          if (user.email.trim().isNotEmpty) email = user.email;
        }
      } catch (_) {}

      List<Map<String, dynamic>> users = <Map<String, dynamic>>[];
      List<Map<String, dynamic>> universities = <Map<String, dynamic>>[];
      List<ProgramModel> programs = <ProgramModel>[];
      Map<String, dynamic> remoteStats = <String, dynamic>{};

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

      try {
        remoteStats = await _supabase.getDashboardStats();
      } catch (_) {}

      if (!mounted) return;
      setState(() {
        _adminName = name.trim().isEmpty ? 'مدير النظام' : name;
        _adminEmail = email;
        _users = users;
        _universities = universities;
        _programs = programs;
        _remoteStats = remoteStats;
        _lastUpdated = DateTime.now();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  Future<void> _loadUnreadNotifications() async {
    try {
      final dynamic cached =
          await HiveStorage.getData('notifications_cache', 'notifications');
      if (cached is List) {
        final int unread = cached
            .whereType<Map>()
            .where((Map n) => n['status'] == 'غير مقروء')
            .length;
        if (mounted) setState(() => _unreadNotifications = unread);
      }
    } catch (_) {}
  }

  Future<void> _logout() async {
    await TokenManager.clearAll();
    await _supabase.signOut();
    if (mounted) context.pushReplacement('/login');
  }

  String _initials(String name) {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '؟';
    final String first = parts.first.substring(0, 1).toUpperCase();
    final String second =
        parts.length > 1 ? parts[1].substring(0, 1).toUpperCase() : '';
    return '$first$second';
  }

  String _formattedDate() {
    const List<String> weekdays = <String>[
      'الإثنين',
      'الثلاثاء',
      'الأربعاء',
      'الخميس',
      'الجمعة',
      'السبت',
      'الأحد',
    ];
    const List<String> months = <String>[
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];
    final DateTime now = DateTime.now();
    return '${weekdays[now.weekday - 1]}، ${now.day} ${months[now.month - 1]} ${now.year}';
  }

  String _formattedTime(DateTime date) {
    final String hour = date.hour.toString().padLeft(2, '0');
    final String minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  int get _verifiedUsers => _users
      .where((Map<String, dynamic> u) => u['email_confirmed'] == true)
      .length;
  int get _unverifiedUsers => _users.length - _verifiedUsers;
  int get _activeUniversities => _universities.where((Map<String, dynamic> u) {
        final String status = (u['status'] ?? 'active').toString();
        return status == 'active' || status == 'نشط';
      }).length;
  int get _pendingUniversities => _universities.where((Map<String, dynamic> u) {
        final String status = (u['status'] ?? '').toString();
        return status == 'pending' || status == 'قيد الانتظار';
      }).length;
  int get _activePrograms =>
      _programs.where((ProgramModel p) => p.isActive).length;

  String _statValue(int localCount, String remoteKey) {
    if (localCount > 0) return localCount.toString();
    final dynamic remoteValue = _remoteStats[remoteKey];
    if (remoteValue is num) return remoteValue.toInt().toString();
    return '—';
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor:
            c.isDark ? c.background : GlassBackground.lightCanvas,
        extendBodyBehindAppBar: true,
        appBar: _buildTopBar(c),
        drawer: _buildDrawer(c),
        body: GlassBackground(
          child: SafeArea(
            bottom: false,
            child: _buildBody(c),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildTopBar(AppColors c) {
    return AppBar(
      toolbarHeight: 64,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleSpacing: 8,
      leadingWidth: 56,
      leading: Builder(
        builder: (BuildContext context) => Padding(
          padding: const EdgeInsetsDirectional.only(start: 10),
          child: Center(
            child: _GlassHeaderIconButton(
              icon: Icons.menu_rounded,
              tooltip: 'فتح القائمة',
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
        ),
      ),
      title: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: Colors.white.withValues(alpha: 0.30)),
            ),
            child: Icon(
              Icons.admin_panel_settings_rounded,
              size: 19,
              color: c.onPrimary,
            ),
          ),
          if (MediaQuery.sizeOf(context).width >= 380) ...<Widget>[
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                'NextStep AI',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.textStyles.titleSmall?.copyWith(
                  color: c.onPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ],
      ),
      actions: <Widget>[
        _GlassHeaderIconButton(
          icon:
              c.isDark ? Icons.light_mode_rounded : Icons.dark_mode_outlined,
          tooltip: c.isDark ? 'الوضع الفاتح' : 'الوضع الداكن',
          onPressed: AppTheme.toggleTheme,
        ),
        const SizedBox(width: 6),
        _GlassHeaderIconButton(
          icon: Icons.notifications_outlined,
          tooltip: 'الإشعارات',
          badgeCount: _unreadNotifications,
          onPressed: () => context.push('/admin/notifications').then(
                (_) => _loadUnreadNotifications(),
              ),
        ),
        const SizedBox(width: 4),
        _buildAccountMenu(c),
        const SizedBox(width: AppSpacing.sm),
      ],
    );
  }

  Widget _buildAccountMenu(AppColors c) {
    return PopupMenuButton<String>(
      tooltip: 'قائمة الحساب',
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: BorderSide(color: c.divider),
      ),
      offset: const Offset(0, 48),
      onSelected: (String value) {
        if (value == 'profile') {
          context.push('/admin/profile');
        } else if (value == 'settings') {
          context.push('/admin/settings');
        } else if (value == 'logout') {
          _logout();
        }
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        _accountItem(
            c, 'profile', Icons.person_outline_rounded, 'الملف الشخصي'),
        _accountItem(c, 'settings', Icons.settings_outlined, 'الإعدادات'),
        const PopupMenuDivider(),
        PopupMenuItem<String>(
          value: 'logout',
          height: 44,
          child: Row(
            children: <Widget>[
              Icon(Icons.logout_rounded, size: 18, color: c.danger),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'تسجيل الخروج',
                style: context.textStyles.bodyMedium?.copyWith(
                  color: c.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
      child: Container(
        width: 38,
        height: 38,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          gradient: AppGradients.hero(c),
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: Text(
          _initials(_adminName),
          style: context.textStyles.labelSmall?.copyWith(
            color: c.onPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  PopupMenuItem<String> _accountItem(
    AppColors c,
    String value,
    IconData icon,
    String label,
  ) {
    return PopupMenuItem<String>(
      value: value,
      height: 44,
      child: Row(
        children: <Widget>[
          Icon(icon, size: 18, color: c.textSecondary),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: context.textStyles.bodyMedium?.copyWith(
              color: c.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(AppColors c) {
    return AppDrawer(
      width: 288,
      children: <Widget>[
        AppDrawerHeader(
          name: _adminName,
          subtitle: _adminEmail.isNotEmpty ? _adminEmail : null,
          roleLabel: 'إدارة',
        ),
        const SizedBox(height: AppSpacing.sm),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: <Widget>[
              AppDrawerItem(
                icon: Icons.dashboard_rounded,
                label: 'لوحة التحكم',
                selected: true,
                onTap: () => Navigator.pop(context),
              ),
              AppDrawerItem(
                icon: Icons.group_rounded,
                label: 'المستخدمون',
                onTap: () {
                  Navigator.pop(context);
                  context.push('/admin/users');
                },
              ),
              AppDrawerItem(
                icon: Icons.account_balance_rounded,
                label: 'الجامعات',
                onTap: () {
                  Navigator.pop(context);
                  context.push('/admin/universities');
                },
              ),
              AppDrawerItem(
                icon: Icons.menu_book_rounded,
                label: 'التخصصات',
                onTap: () {
                  Navigator.pop(context);
                  context.push('/admin/programs');
                },
              ),
              AppDrawerItem(
                icon: Icons.analytics_rounded,
                label: 'التقارير',
                onTap: () {
                  Navigator.pop(context);
                  context.push('/admin/reports');
                },
              ),
              AppDrawerItem(
                icon: Icons.memory_rounded,
                label: 'استخدام الذكاء الاصطناعي',
                onTap: () {
                  Navigator.pop(context);
                  context.push('/admin/llm-usage');
                },
              ),
              AppDrawerItem(
                icon: Icons.notifications_rounded,
                label: 'الإشعارات',
                badgeCount: _unreadNotifications,
                onTap: () {
                  Navigator.pop(context);
                  context.push('/admin/notifications').then(
                        (_) => _loadUnreadNotifications(),
                      );
                },
              ),
              const AppDrawerSectionLabel(label: 'الحساب'),
              AppDrawerItem(
                icon: Icons.person_rounded,
                label: 'الملف الشخصي',
                onTap: () {
                  Navigator.pop(context);
                  context.push('/admin/profile');
                },
              ),
              AppDrawerItem(
                icon: Icons.settings_rounded,
                label: 'الإعدادات',
                onTap: () {
                  Navigator.pop(context);
                  context.push('/admin/settings');
                },
              ),
            ],
          ),
        ),
        const Divider(),
        AppDrawerItem(
          icon: Icons.logout_rounded,
          label: 'تسجيل الخروج',
          destructive: true,
          onTap: _logout,
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }

  Widget _buildBody(AppColors c) {
    if (_isLoading) {
      return const AppLoadingState(message: 'جارٍ تحميل لوحة التحكم...');
    }
    if (_hasError) {
      return AppErrorState(
        message: _errorMessage ?? 'يرجى المحاولة مرة أخرى.',
        onRetry: _loadAdminData,
      );
    }

    return RefreshIndicator(
      color: c.primary,
      backgroundColor: c.surface,
      onRefresh: _loadAdminData,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: <Widget>[
          SliverToBoxAdapter(
            child: AppPageBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _buildWelcomeCard(c),
                  const SizedBox(height: AppSpacing.xl),
                  _buildStatsGrid(c),
                  const SizedBox(height: AppSpacing.xl),
                  _buildQuickActions(c),
                  const SizedBox(height: AppSpacing.xl),
                  _buildAttentionSection(c),
                  const SizedBox(height: AppSpacing.xl),
                  _buildRoleOverview(c),
                  const SizedBox(height: AppSpacing.xl),
                  _buildRecentUsers(c),
                  const SizedBox(height: AppSpacing.xxxl),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard(AppColors c) {
    return GlassSurface(
      borderRadius: BorderRadius.circular(28),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: c.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.calendar_today_rounded,
                  size: 14,
                  color: c.primary,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    _formattedDate(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textStyles.labelSmall?.copyWith(
                      color: c.primaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'مرحباً بعودتك',
            style: context.textStyles.bodyMedium?.copyWith(
              color: c.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _adminName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.headlineSmall?.copyWith(
              color: c.textPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            _lastUpdated == null
                ? 'جارٍ مزامنة بيانات الإدارة.'
                : 'آخر تحديث للبيانات المحلية ${_formattedTime(_lastUpdated!)}.',
            style: context.textStyles.bodySmall?.copyWith(
              color: c.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              _HeroButton(
                label: 'إدارة المستخدمين',
                icon: Icons.group_rounded,
                onTap: () => context.push('/admin/users'),
              ),
              _HeroGhostButton(
                label: 'التقارير',
                icon: Icons.analytics_rounded,
                onTap: () => context.push('/admin/reports'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(AppColors c) {
    final bool hasLocalData =
        _users.isNotEmpty || _universities.isNotEmpty || _programs.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppSectionHeader(
          title: 'نظرة عامة',
          subtitle: hasLocalData
              ? 'بيانات محفوظة على هذا الجهاز'
              : 'لا تتوفر بيانات محلية بعد',
          icon: Icons.insights_rounded,
          trailing: hasLocalData
              ? const AppBadge(
                  label: 'محلي',
                  tone: AppBadgeTone.info,
                  icon: Icons.devices_rounded,
                  dense: true,
                )
              : null,
        ),
        const SizedBox(height: AppSpacing.md),
        AppAdaptiveGrid(
          minItemWidth: 160,
          maxColumns: 4,
          spacing: AppSpacing.sm,
          children: <Widget>[
            AdminStatCard(
              label: 'المستخدمون',
              value: _statValue(_users.length, 'totalUsers'),
              icon: Icons.group_rounded,
              tone: c.info,
              soft: c.infoSoft,
              helper: _users.isEmpty
                  ? 'لم تُحمّل بيانات المستخدمين'
                  : '$_verifiedUsers موثّق • $_unverifiedUsers غير موثّق',
              onTap: () => context.push('/admin/users'),
            ),
            AdminStatCard(
              label: 'الجامعات',
              value: _statValue(_universities.length, 'totalUniversities'),
              icon: Icons.account_balance_rounded,
              tone: c.success,
              soft: c.successSoft,
              helper: _universities.isEmpty
                  ? 'لا توجد جامعات محفوظة'
                  : '$_activeUniversities نشطة • $_pendingUniversities بالانتظار',
              onTap: () => context.push('/admin/universities'),
            ),
            AdminStatCard(
              label: 'التخصصات',
              value: _statValue(_programs.length, 'totalPrograms'),
              icon: Icons.menu_book_rounded,
              tone: c.purple,
              soft: c.purpleSoft,
              helper: _programs.isEmpty
                  ? 'لا توجد تخصصات محفوظة'
                  : '$_activePrograms نشط من ${_programs.length}',
              onTap: () => context.push('/admin/programs'),
            ),
            AdminStatCard(
              label: 'مراكز التدريب',
              value: _statValue(0, 'totalTrainingCenters'),
              icon: Icons.school_rounded,
              tone: c.warning,
              soft: c.warningSoft,
              helper: 'غير متاح للعرض من هذا الجهاز',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions(AppColors c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const AppSectionHeader(
          title: 'إجراءات سريعة',
          subtitle: 'المهام الإدارية الأكثر استخداماً',
          icon: Icons.bolt_rounded,
        ),
        const SizedBox(height: AppSpacing.md),
        AppAdaptiveGrid(
          minItemWidth: 170,
          maxColumns: 3,
          spacing: AppSpacing.sm,
          children: _quickActions.map((_QuickAction action) {
            final (Color tone, Color soft) = _actionTone(c, action.toneIndex);
            return AppCard(
              onTap: () => context.push(action.route),
              semanticLabel: action.label,
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: soft,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(action.icon, size: 20, color: tone),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      action.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.titleSmall?.copyWith(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_left_rounded,
                    size: 18,
                    color: c.textHint,
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  (Color, Color) _actionTone(AppColors c, int index) {
    return switch (index % 6) {
      0 => (c.info, c.infoSoft),
      1 => (c.success, c.successSoft),
      2 => (c.purple, c.purpleSoft),
      3 => (c.warning, c.warningSoft),
      4 => (c.accent, c.accentSoft),
      _ => (c.textSecondary, c.surfaceAlt),
    };
  }

  Widget _buildAttentionSection(AppColors c) {
    final List<Widget> items = <Widget>[];

    if (_unverifiedUsers > 0) {
      items.add(
        _attentionItem(
          c: c,
          icon: Icons.verified_user_outlined,
          tone: c.warning,
          soft: c.warningSoft,
          title: '$_unverifiedUsers مستخدم بحاجة إلى توثيق',
          subtitle: 'راجع حسابات المستخدمين غير الموثقة.',
          onTap: () => context.push('/admin/users'),
        ),
      );
    }

    if (_pendingUniversities > 0) {
      items.add(
        _attentionItem(
          c: c,
          icon: Icons.hourglass_top_rounded,
          tone: c.info,
          soft: c.infoSoft,
          title: '$_pendingUniversities جامعة بانتظار المراجعة',
          subtitle: 'راجع طلبات الجامعات المعلّقة.',
          onTap: () => context.push('/admin/universities'),
        ),
      );
    }

    if (_unreadNotifications > 0) {
      items.add(
        _attentionItem(
          c: c,
          icon: Icons.notifications_active_outlined,
          tone: c.purple,
          soft: c.purpleSoft,
          title: '$_unreadNotifications إشعار غير مقروء',
          subtitle: 'افتح مركز الإشعارات لمتابعة التحديثات.',
          onTap: () => context.push('/admin/notifications'),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const AppSectionHeader(
          title: 'بحاجة إلى متابعة',
          subtitle: 'مهام إدارية مبنية على البيانات المتاحة',
          icon: Icons.task_alt_rounded,
        ),
        const SizedBox(height: AppSpacing.md),
        if (items.isEmpty)
          AppCard(
            child: Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: c.successSoft,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    color: c.success,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'لا توجد مهام معلّقة على البيانات المحلية حالياً.',
                    style: context.textStyles.bodyMedium?.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          ...items,
      ],
    );
  }

  Widget _attentionItem({
    required AppColors c,
    required IconData icon,
    required Color tone,
    required Color soft,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return AppCard(
      onTap: onTap,
      semanticLabel: title,
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 20, color: tone),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.titleSmall?.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textStyles.bodySmall?.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_left_rounded, size: 18, color: c.textHint),
        ],
      ),
    );
  }

  Widget _buildRoleOverview(AppColors c) {
    final int total = _users.length;
    final int students =
        _users.where((Map<String, dynamic> u) => u['role'] == 'student').length;
    final int universities = _users
        .where((Map<String, dynamic> u) => u['role'] == 'university')
        .length;
    final int admins =
        _users.where((Map<String, dynamic> u) => u['role'] == 'admin').length;
    final int others = total - students - universities - admins;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.pie_chart_outline_rounded, size: 20, color: c.primary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  'توزيع المستخدمين',
                  style: context.textStyles.titleMedium?.copyWith(
                    color: c.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (total > 0)
                Text(
                  '$total حساب',
                  style: context.textStyles.labelSmall?.copyWith(
                    color: c.textSecondary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (total == 0)
            Text(
              'لا توجد بيانات مستخدمين محفوظة لعرض التوزيع.',
              style: context.textStyles.bodySmall?.copyWith(
                color: c.textSecondary,
              ),
            )
          else ...<Widget>[
            _roleRow(c, 'طلاب', students, total, c.info),
            const SizedBox(height: AppSpacing.sm),
            _roleRow(c, 'جامعات', universities, total, c.success),
            const SizedBox(height: AppSpacing.sm),
            _roleRow(c, 'إدارة', admins, total, c.purple),
            if (others > 0) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              _roleRow(c, 'أدوار أخرى', others, total, c.textSecondary),
            ],
          ],
        ],
      ),
    );
  }

  Widget _roleRow(
    AppColors c,
    String label,
    int value,
    int total,
    Color color,
  ) {
    final double ratio = total == 0 ? 0 : value / total;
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
              '$value',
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
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentUsers(AppColors c) {
    final List<Map<String, dynamic>> recent =
        List<Map<String, dynamic>>.from(_users);
    recent.sort((Map<String, dynamic> a, Map<String, dynamic> b) {
      final DateTime? ad = DateTime.tryParse(
        (a['created_at'] ?? '').toString(),
      );
      final DateTime? bd = DateTime.tryParse(
        (b['created_at'] ?? '').toString(),
      );
      return (bd ?? DateTime.fromMillisecondsSinceEpoch(0)).compareTo(
        ad ?? DateTime.fromMillisecondsSinceEpoch(0),
      );
    });
    final List<Map<String, dynamic>> latest = recent.take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppSectionHeader(
          title: 'أحدث المستخدمين',
          subtitle: _users.isEmpty ? null : 'آخر الحسابات المحفوظة محلياً',
          icon: Icons.people_alt_rounded,
          actionLabel: _users.isEmpty ? null : 'عرض الكل',
          onAction: _users.isEmpty ? null : () => context.push('/admin/users'),
        ),
        const SizedBox(height: AppSpacing.md),
        if (latest.isEmpty)
          AppCard(
            child: Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: c.primarySoft,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(
                    Icons.person_off_outlined,
                    color: c.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'لا توجد بيانات مستخدمين محفوظة. أضف مستخدماً أو حدّث القائمة.',
                    style: context.textStyles.bodySmall?.copyWith(
                      color: c.textSecondary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => context.push('/admin/users/add'),
                  child: const Text('إضافة'),
                ),
              ],
            ),
          )
        else
          ...latest.map((Map<String, dynamic> user) {
            final String name = (user['name'] ?? 'مستخدم').toString();
            final String email = (user['email'] ?? '').toString();
            final String role = (user['role'] ?? 'student').toString();
            final bool verified = user['email_confirmed'] == true;
            return AppCard(
              margin: const EdgeInsets.only(bottom: AppSpacing.xs),
              padding: const EdgeInsets.all(AppSpacing.sm),
              onTap: () => context.push('/admin/users'),
              semanticLabel: name,
              child: Row(
                children: <Widget>[
                  CircleAvatar(
                    radius: 21,
                    backgroundColor: c.primarySoft,
                    child: Text(
                      _initials(name),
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
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textStyles.titleSmall?.copyWith(
                            color: c.textPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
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
                  const SizedBox(width: AppSpacing.xs),
                  AppBadge(
                    label: _roleLabel(role),
                    tone: _roleTone(role),
                    dense: true,
                  ),
                  const SizedBox(width: AppSpacing.xxs),
                  Icon(
                    verified
                        ? Icons.verified_rounded
                        : Icons.error_outline_rounded,
                    size: 17,
                    color: verified ? c.success : c.warning,
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  String _roleLabel(String role) {
    return switch (role) {
      'student' => 'طالب',
      'university' => 'جامعة',
      'admin' => 'إدارة',
      _ => role,
    };
  }

  AppBadgeTone _roleTone(String role) {
    return switch (role) {
      'student' => AppBadgeTone.info,
      'university' => AppBadgeTone.success,
      'admin' => AppBadgeTone.purple,
      _ => AppBadgeTone.neutral,
    };
  }
}

class _QuickAction {
  final IconData icon;
  final String label;
  final String route;
  final int toneIndex;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.route,
    required this.toneIndex,
  });
}

class _HeroButton extends StatelessWidget {
  const _HeroButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    return Material(
      color: c.primary,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 18, color: c.onPrimary),
              const SizedBox(width: 6),
              Text(
                label,
                style: context.textStyles.labelLarge?.copyWith(
                  color: c.onPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroGhostButton extends StatelessWidget {
  const _HeroGhostButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    return Material(
      color: c.primarySoft,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 18, color: c.primaryText),
              const SizedBox(width: 6),
              Text(
                label,
                style: context.textStyles.labelLarge?.copyWith(
                  color: c.primaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassHeaderIconButton extends StatelessWidget {
  const _GlassHeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Material(
              color: Colors.white.withValues(alpha: 0.14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.30)),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                child: SizedBox(
                  width: 42,
                  height: 42,
                  child: Icon(icon, size: 20, color: c.onPrimary),
                ),
              ),
            ),
            if (badgeCount > 0)
              PositionedDirectional(
                top: -4,
                end: -4,
                child: AppCountBadge(count: badgeCount, max: 9),
              ),
          ],
        ),
      ),
    );
  }
}
