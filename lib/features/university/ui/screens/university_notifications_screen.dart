import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_dialogs.dart';
import 'package:nextstep_ai_app/core/widgets/app_page_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_snack.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';
import 'package:nextstep_ai_app/core/widgets/app_states.dart';

class UniversityNotificationsScreen extends StatefulWidget {
  const UniversityNotificationsScreen({super.key});

  @override
  State<UniversityNotificationsScreen> createState() =>
      _UniversityNotificationsScreenState();
}

class _UniversityNotificationsScreenState
    extends State<UniversityNotificationsScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _pulseController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  String _selectedFilter = 'الكل';
  final List<String> _filters = <String>['الكل', 'غير مقروء', 'مقروء', 'مهمة'];

  List<Map<String, dynamic>> _notifications = <Map<String, dynamic>>[];
  bool _isLoading = true;
  bool _selectMode = false;
  final List<int> _selectedIds = <int>[];

  final List<Map<String, dynamic>> _dummyNotifications = <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 1,
      'title': 'طالب جديد!',
      'body': 'تم تسجيل طالب جديد في تخصص هندسة الحاسوب',
      'time': DateTime.now().subtract(const Duration(minutes: 5)),
      'isRead': false,
      'isImportant': true,
      'type': 'student',
      'icon': Icons.person_add_rounded,
    },
    <String, dynamic>{
      'id': 2,
      'title': 'تحديث التخصصات',
      'body': 'تم إضافة 3 تخصصات جديدة للعام الدراسي القادم',
      'time': DateTime.now().subtract(const Duration(hours: 2)),
      'isRead': false,
      'isImportant': false,
      'type': 'program',
      'icon': Icons.school_rounded,
    },
    <String, dynamic>{
      'id': 3,
      'title': 'طلب استشارة',
      'body': 'طالب يطلب استشارة أكاديمية حول تخصص الذكاء الاصطناعي',
      'time': DateTime.now().subtract(const Duration(days: 1)),
      'isRead': true,
      'isImportant': false,
      'type': 'consultation',
      'icon': Icons.chat_rounded,
    },
    <String, dynamic>{
      'id': 4,
      'title': 'تحديث بيانات الجامعة',
      'body': 'تم تحديث معلومات الجامعة بنجاح في المنصة',
      'time': DateTime.now().subtract(const Duration(days: 2)),
      'isRead': true,
      'isImportant': true,
      'type': 'update',
      'icon': Icons.update_rounded,
    },
    <String, dynamic>{
      'id': 5,
      'title': 'مرحباً في NextStep AI',
      'body': 'نرحب بجامعتكم في منصة الإرشاد الأكاديمي',
      'time': DateTime.now().subtract(const Duration(days: 3)),
      'isRead': true,
      'isImportant': false,
      'type': 'welcome',
      'icon': Icons.auto_awesome_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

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

    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await Future<void>.delayed(const Duration(seconds: 1));
      _notifications = _dummyNotifications;

      setState(() {
        _isLoading = false;
        _animationController.forward();
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshNotifications() async {
    await Future<void>.delayed(const Duration(seconds: 1));

    final newNotification = <String, dynamic>{
      'id': DateTime.now().millisecondsSinceEpoch,
      'title': 'إشعار جديد!',
      'body': 'تم إضافة طالب جديد إلى نظامك',
      'time': DateTime.now(),
      'isRead': false,
      'isImportant': false,
      'type': 'new',
      'icon': Icons.notifications_active_rounded,
    };

    if (!mounted) return;
    setState(() {
      _notifications.insert(0, newNotification);
    });
  }

  List<Map<String, dynamic>> get _filteredNotifications {
    var filtered = _notifications;

    if (_selectedFilter == 'غير مقروء') {
      filtered = filtered.where((n) => !n['isRead']).toList();
    } else if (_selectedFilter == 'مقروء') {
      filtered = filtered.where((n) => n['isRead']).toList();
    } else if (_selectedFilter == 'مهمة') {
      filtered = filtered.where((n) => n['isImportant'] as bool).toList();
    }

    return filtered;
  }

  int get _unreadCount {
    return _notifications.where((n) => !n['isRead']).length;
  }

  void _markAsRead(int id) {
    setState(() {
      final index = _notifications.indexWhere((n) => n['id'] == id);
      if (index != -1) {
        _notifications[index]['isRead'] = true;
      }
    });
  }

  void _markAllAsRead() {
    setState(() {
      for (var notification in _notifications) {
        notification['isRead'] = true;
      }
    });
    _showSnackBar('تم تحديد جميع الإشعارات كمقروءة');
  }

  void _deleteNotification(int id) {
    setState(() {
      _notifications.removeWhere((n) => n['id'] == id);
    });
    _showSnackBar('تم حذف الإشعار');
  }

  void _deleteAllNotifications() {
    setState(() {
      _notifications.clear();
      _selectMode = false;
      _selectedIds.clear();
    });
    _showSnackBar('تم حذف جميع الإشعارات');
  }

  void _toggleSelectMode() {
    setState(() {
      _selectMode = !_selectMode;
      if (!_selectMode) {
        _selectedIds.clear();
      }
    });
  }

  void _toggleSelection(int id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _deleteSelected() {
    setState(() {
      _notifications.removeWhere((n) => _selectedIds.contains(n['id']));
      _selectedIds.clear();
      _selectMode = false;
    });
    _showSnackBar('تم حذف الإشعارات المحددة');
  }

  void _showSnackBar(String message) {
    AppSnack.success(context, message);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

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
          child: Column(
            children: <Widget>[
              _buildHeader(c),
            Expanded(
              child: _isLoading
                  ? const AppLoadingState(message: 'جاري تحميل الإشعارات...')
                  : RefreshIndicator(
                      onRefresh: _refreshNotifications,
                      color: c.primary,
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: SlideTransition(
                          position: _slideAnimation,
                          child: _filteredNotifications.isEmpty
                              ? CustomScrollView(
                                  physics: const AlwaysScrollableScrollPhysics(
                                    parent: BouncingScrollPhysics(),
                                  ),
                                  slivers: <Widget>[
                                    SliverFillRemaining(
                                      hasScrollBody: false,
                                      child: _buildEmptyState(c),
                                    ),
                                  ],
                                )
                              : ListView.builder(
                                  physics: const AlwaysScrollableScrollPhysics(
                                    parent: BouncingScrollPhysics(),
                                  ),
                                  padding: const EdgeInsetsDirectional.fromSTEB(
                                    AppSpacing.md,
                                    AppSpacing.sm,
                                    AppSpacing.md,
                                    AppSpacing.xl,
                                  ),
                                  itemCount: _filteredNotifications.length,
                                  itemBuilder: (context, index) {
                                    final notification =
                                        _filteredNotifications[index];
                                    return _buildNotificationCard(
                                      c,
                                      notification,
                                    );
                                  },
                                ),
                        ),
                      ),
                    ),
            ),
          ],
          ),
        ),
        floatingActionButton:
            _unreadCount > 0 && !_selectMode ? _buildFAB(c) : null,
      ),
    );
  }

  Widget _buildHeader(AppColors c) {
    return AppPageHeader(
      title: _selectMode ? 'اختيار (${_selectedIds.length})' : 'الإشعارات',
      subtitle: _selectMode
          ? 'حدد الإشعارات التي تريد حذفها'
          : _unreadCount > 0
              ? 'لديك $_unreadCount إشعار غير مقروء'
              : 'كل الإشعارات مقروءة',
      onBack: _selectMode ? _toggleSelectMode : () => Navigator.pop(context),
      actions: <Widget>[
        if (_selectMode && _selectedIds.isNotEmpty)
          AppIconAction(
            icon: Icons.delete_rounded,
            tooltip: 'حذف المحدد',
            onPressed: _deleteSelected,
            background: Colors.white.withValues(alpha: 0.16),
            foreground: c.onPrimary,
          )
        else if (!_selectMode)
          PopupMenuButton<String>(
            tooltip: 'خيارات الإشعارات',
            icon: Icon(Icons.more_vert_rounded, color: c.onPrimary),
            onSelected: (String value) {
              if (value == 'mark_all_read') {
                _markAllAsRead();
              } else if (value == 'delete_all') {
                _showDeleteAllDialog();
              } else if (value == 'select') {
                _toggleSelectMode();
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'select',
                child: Row(
                  children: <Widget>[
                    Icon(Icons.checklist_rounded, size: 20),
                    SizedBox(width: AppSpacing.xs),
                    Text('تحديد'),
                  ],
                ),
              ),
              const PopupMenuItem<String>(
                value: 'mark_all_read',
                child: Row(
                  children: <Widget>[
                    Icon(Icons.done_all_rounded, size: 20),
                    SizedBox(width: AppSpacing.xs),
                    Text('تحديد الكل كمقروء'),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'delete_all',
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: c.danger,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text('حذف الكل', style: TextStyle(color: c.danger)),
                  ],
                ),
              ),
            ],
          ),
      ],
      child: _buildFilterSection(c),
    );
  }

  Widget _buildFilterSection(AppColors c) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (BuildContext context, int index) {
          final String filter = _filters[index];
          final bool selected = _selectedFilter == filter;
          return _FilterPill(
            label: filter,
            selected: selected,
            onTap: () {
              setState(() => _selectedFilter = filter);
              HapticFeedback.lightImpact();
            },
          );
        },
      ),
    );
  }

  Widget _buildNotificationCard(
    AppColors c,
    Map<String, dynamic> notification,
  ) {
    final bool isSelected = _selectedIds.contains(notification['id']);
    final bool isRead = notification['isRead'] as bool;
    final bool isImportant = notification['isImportant'] as bool;
    final (Color tone, Color soft) = _toneFor(
      c,
      notification['type'] as String,
    );

    return Dismissible(
      key: Key(notification['id'].toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
        margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
        decoration: BoxDecoration(
          color: c.dangerSoft,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: c.danger.withValues(alpha: 0.3)),
        ),
        child: Icon(
          Icons.delete_rounded,
          color: c.danger,
          size: 26,
        ),
      ),
      onDismissed: (_) {
        _deleteNotification(notification['id']);
      },
      child: GestureDetector(
        onLongPress: () {
          if (!_selectMode) {
            HapticFeedback.heavyImpact();
            _toggleSelectMode();
            _toggleSelection(notification['id']);
          }
        },
        child: AppCard(
          margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
          padding: const EdgeInsets.all(AppSpacing.md),
          borderColor: isSelected ? c.primary : c.divider,
          gradient: isRead
              ? null
              : LinearGradient(
                  begin: AlignmentDirectional.topEnd,
                  end: AlignmentDirectional.bottomStart,
                  colors: <Color>[c.primarySoft, c.glassFill],
                ),
          semanticLabel: notification['title'] as String,
          onTap: () {
            if (_selectMode) {
              _toggleSelection(notification['id']);
              HapticFeedback.mediumImpact();
            } else {
              if (!isRead) {
                _markAsRead(notification['id']);
                HapticFeedback.lightImpact();
              }
              _showNotificationDetail(notification);
            }
          },
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: soft,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: tone.withValues(alpha: 0.22)),
                    ),
                    child: Icon(
                      notification['icon'] as IconData,
                      color: tone,
                      size: 23,
                    ),
                  ),
                  if (!isRead && !_selectMode)
                    PositionedDirectional(
                      top: -3,
                      end: -3,
                      child: AnimatedBuilder(
                        animation: _pulseController,
                        builder: (context, child) {
                          return Container(
                            width: 12 + _pulseController.value * 4,
                            height: 12 + _pulseController.value * 4,
                            decoration: BoxDecoration(
                              color: c.info,
                              shape: BoxShape.circle,
                              border: Border.all(color: c.surface, width: 2),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            notification['title'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textStyles.titleSmall?.copyWith(
                              fontWeight:
                                  isRead ? FontWeight.w600 : FontWeight.w800,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        if (!_selectMode)
                          IconButton(
                            tooltip: 'خيارات الإشعار',
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.more_vert_rounded,
                              size: 19,
                              color: c.textHint,
                            ),
                            onPressed: () {
                              _showNotificationMenu(notification);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      notification['body'] as String,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.bodySmall?.copyWith(
                        color: c.textSecondary,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xxs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.schedule_rounded,
                              size: 14,
                              color: c.textHint,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatTime(notification['time'] as DateTime),
                              style: context.textStyles.labelSmall?.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        if (!isRead)
                          AppBadge(
                            label: 'غير مقروء',
                            tone: AppBadgeTone.info,
                            showDot: true,
                            dense: true,
                          ),
                        if (isImportant)
                          const AppBadge(
                            label: 'مهم',
                            tone: AppBadgeTone.warning,
                            icon: Icons.star_rounded,
                            dense: true,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_selectMode) ...<Widget>[
                const SizedBox(width: AppSpacing.sm),
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSelected ? c.primary : c.surfaceAlt,
                    border: Border.all(
                      color: isSelected ? c.primary : c.divider,
                      width: 2,
                    ),
                  ),
                  child: isSelected
                      ? Icon(
                          Icons.check_rounded,
                          size: 17,
                          color: c.onPrimary,
                        )
                      : null,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppColors c) {
    return AppEmptyState(
      icon: Icons.notifications_off_rounded,
      title: _selectedFilter == 'الكل'
          ? 'لا توجد إشعارات'
          : 'لا توجد إشعارات في هذا الفلتر',
      message: _selectedFilter == 'الكل'
          ? 'سنخبرك عندما تصل إشعارات جديدة'
          : 'جرب تغيير الفلتر لمشاهدة إشعارات أخرى',
      actionLabel: _selectedFilter != 'الكل' ? 'عرض الكل' : null,
      onAction: _selectedFilter != 'الكل'
          ? () {
              setState(() {
                _selectedFilter = 'الكل';
              });
              HapticFeedback.lightImpact();
            }
          : null,
    );
  }

  Widget _buildFAB(AppColors c) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Container(
              width: 56 + _pulseController.value * 8,
              height: 56 + _pulseController.value * 8,
              decoration: BoxDecoration(
                color: c.primary.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
            ),
            FloatingActionButton(
              tooltip: 'عرض غير المقروء',
              onPressed: () {
                setState(() {
                  _selectedFilter = 'غير مقروء';
                });
                HapticFeedback.mediumImpact();
              },
              child: Icon(Icons.mark_email_unread_rounded, color: c.onPrimary),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showDeleteAllDialog() async {
    final bool confirmed = await showAppConfirmDialog(
      context,
      title: 'حذف جميع الإشعارات',
      message: 'هل أنت متأكد من رغبتك في حذف جميع الإشعارات؟',
      confirmLabel: 'حذف الكل',
      destructive: true,
      icon: Icons.delete_sweep_rounded,
    );
    if (confirmed && mounted) _deleteAllNotifications();
  }

  void _showNotificationDetail(Map<String, dynamic> notification) {
    final (Color tone, Color soft) = _toneFor(
      context.appColors,
      notification['type'] as String,
    );

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        final AppColors c = sheetContext.appColors;
        return Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            color: c.glassFill,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.xl),
            ),
            border: Border(top: BorderSide(color: c.glassBorder)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: c.divider,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: <Widget>[
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: soft,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Icon(
                        notification['icon'] as IconData,
                        color: tone,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        notification['title'] as String,
                        style: context.textStyles.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (notification['isImportant'] as bool)
                      const AppBadge(
                        label: 'مهم',
                        tone: AppBadgeTone.warning,
                        icon: Icons.star_rounded,
                        dense: true,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  notification['body'] as String,
                  style: context.textStyles.bodyMedium?.copyWith(
                    color: c.textSecondary,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.schedule_rounded,
                      size: 15,
                      color: c.textHint,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatTime(notification['time'] as DateTime),
                      style: context.textStyles.labelSmall?.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: AppSecondaryButton(
                        label: notification['isRead'] as bool
                            ? 'مقروء'
                            : 'تحديد كمقروء',
                        icon: Icons.mark_email_read_outlined,
                        compact: true,
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          if (!(notification['isRead'] as bool)) {
                            _markAsRead(notification['id'] as int);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppPrimaryButton(
                        label: 'حذف',
                        icon: Icons.delete_outline_rounded,
                        compact: true,
                        danger: true,
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          _deleteNotification(notification['id'] as int);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showNotificationMenu(Map<String, dynamic> notification) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        final AppColors c = sheetContext.appColors;
        return Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          decoration: BoxDecoration(
            color: c.glassFill,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.xl),
            ),
            border: Border(top: BorderSide(color: c.glassBorder)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AppSheetOption(
                  icon: Icons.mark_email_read_outlined,
                  title: 'تحديد كمقروء',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    if (!(notification['isRead'] as bool)) {
                      _markAsRead(notification['id'] as int);
                    }
                  },
                ),
                AppSheetOption(
                  icon: notification['isImportant'] as bool
                      ? Icons.star_outline_rounded
                      : Icons.star_rounded,
                  title: notification['isImportant'] as bool
                      ? 'إزالة من المهمة'
                      : 'تحديد كمهم',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    setState(() {
                      final index = _notifications.indexWhere(
                        (n) => n['id'] == notification['id'],
                      );
                      if (index != -1) {
                        _notifications[index]['isImportant'] =
                            !(_notifications[index]['isImportant'] as bool);
                      }
                    });
                  },
                ),
                AppSheetOption(
                  icon: Icons.delete_outline_rounded,
                  title: 'حذف',
                  destructive: true,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _deleteNotification(notification['id'] as int);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inHours < 1) return 'منذ ${diff.inMinutes} دقيقة';
    if (diff.inDays < 1) return 'منذ ${diff.inHours} ساعة';
    if (diff.inDays < 7) return 'منذ ${diff.inDays} يوم';
    return 'منذ ${(diff.inDays / 7).round()} أسبوع';
  }
}

(Color, Color) _toneFor(AppColors c, String type) {
  switch (type) {
    case 'program':
      return (c.success, c.successSoft);
    case 'consultation':
      return (c.warning, c.warningSoft);
    case 'update':
      return (c.purple, c.purpleSoft);
    case 'welcome':
      return (c.accent, c.accentSoft);
    case 'new':
      return (c.danger, c.dangerSoft);
    case 'student':
    default:
      return (c.info, c.infoSoft);
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: selected
            ? c.onPrimary.withValues(alpha: 0.18)
            : c.onPrimary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(
                color: selected
                    ? c.onPrimary.withValues(alpha: 0.55)
                    : c.onPrimary.withValues(alpha: 0.18),
              ),
            ),
            child: Text(
              label,
              style: context.textStyles.labelMedium?.copyWith(
                color: c.onPrimary,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
