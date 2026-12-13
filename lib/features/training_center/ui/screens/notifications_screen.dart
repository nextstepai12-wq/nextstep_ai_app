import 'package:flutter/material.dart';

import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_page_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_responsive.dart';
import 'package:nextstep_ai_app/core/widgets/app_snack.dart';
import 'package:nextstep_ai_app/core/widgets/app_states.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';

import '../widgets/training_center_drawer.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String _selectedFilter = 'الكل';

  final List<String> _filters = <String>[
    'الكل',
    'الطلاب',
    'الدورات',
    'النظام',
  ];

  final List<Map<String, dynamic>> _notifications = <Map<String, dynamic>>[
    <String, dynamic>{
      'id': '1',
      'title': 'تسجيل طالب جديد',
      'message': 'قام أحمد محمد بالتسجيل في دورة "مقدمة في الذكاء الاصطناعي".',
      'time': 'منذ 5 دقائق',
      'isRead': false,
      'type': 'students',
      'date': 'اليوم',
      'action': 'عرض الملف الشخصي',
    },
    <String, dynamic>{
      'id': '2',
      'title': 'تحديث منهج الدورة',
      'message': 'تم إضافة مواد دراسية جديدة لدورة "تحليل البيانات المتقدم".',
      'time': 'منذ ساعتين',
      'isRead': false,
      'type': 'courses',
      'date': 'اليوم',
      'action': 'عرض الدورة',
    },
    <String, dynamic>{
      'id': '3',
      'title': 'تنبيه النظام: صيانة مجدولة',
      'message':
          'ستتوقف المنصة عن العمل للصيانة الدورية يوم الجمعة القادم لمدة ساعتين.',
      'time': 'أمس، 14:30',
      'isRead': true,
      'type': 'system',
      'date': 'أمس',
      'action': 'التفاصيل',
    },
    <String, dynamic>{
      'id': '4',
      'title': 'إكمال دورة تدريبية',
      'message': 'قامت سارة عبدالله بإكمال دورة "التسويق الرقمي" بنجاح.',
      'time': 'أمس، 10:15',
      'isRead': true,
      'type': 'students',
      'date': 'أمس',
      'action': 'عرض الشهادة',
    },
    <String, dynamic>{
      'id': '5',
      'title': 'دورة جديدة مضافة',
      'message': 'تم إضافة دورة "إدارة المشاريع الاحترافية" إلى قائمة البرامج.',
      'time': 'منذ 3 أيام',
      'isRead': true,
      'type': 'courses',
      'date': 'هذا الأسبوع',
      'action': 'عرض الدورة',
    },
    <String, dynamic>{
      'id': '6',
      'title': 'تقييم جديد',
      'message': 'قام خالد سعيد بتقييم دورة "أساسيات البرمجة" بـ 4.5 نجوم.',
      'time': 'منذ 4 أيام',
      'isRead': true,
      'type': 'system',
      'date': 'هذا الأسبوع',
      'action': null,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final int unreadCount =
        _notifications.where((n) => n['isRead'] == false).length;

    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: isDark ? c.background : GlassBackground.lightCanvas,
      drawer: const TrainingCenterDrawer(),
      body: GlassBackground(
        showTopCircle: false,
        child: Column(
          children: <Widget>[
          AppPageHeader(
            title: 'الإشعارات',
            subtitle: unreadCount > 0
                ? 'لديك $unreadCount إشعارات غير مقروءة'
                : 'أنت على اطلاع بكل شيء',
            showBack: false,
            actions: <Widget>[
              AppIconAction(
                icon: Icons.menu_rounded,
                tooltip: 'القائمة',
                onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                background: c.onPrimary.withValues(alpha: 0.16),
                foreground: c.onPrimary,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            child: Row(
              children: <Widget>[
                const SampleDataBadge(),
                const Spacer(),
                TextButton.icon(
                  onPressed: unreadCount > 0 ? _markAllAsRead : null,
                  icon: const Icon(Icons.done_all_rounded, size: 18),
                  label: const Text('قراءة الكل'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          _buildFilterTabs(context),
          const SizedBox(height: AppSpacing.xs),
          Expanded(child: _buildNotificationsList(context)),
        ],
        ),
      ),
    );
  }

  Widget _buildFilterTabs(BuildContext context) {
    final AppColors c = context.appColors;
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
        ),
        itemCount: _filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (context, index) {
          final String filter = _filters[index];
          final bool active = _selectedFilter == filter;
          final int count = _getFilterCount(filter);

          return Semantics(
            button: true,
            selected: active,
            label: '$filter، $count إشعار',
            child: InkWell(
              onTap: () => setState(() => _selectedFilter = filter),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: active ? c.warning : c.surface,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: active ? null : Border.all(color: c.divider),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      filter,
                      style: context.textStyles.labelLarge?.copyWith(
                        fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                        color: active
                            ? (c.isDark
                                ? const Color(0xFF231400)
                                : Colors.white)
                            : c.textSecondary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xxs),
                    Container(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: active
                            ? (c.isDark
                                ? const Color(0xFF231400).withValues(
                                    alpha: 0.18,
                                  )
                                : Colors.white.withValues(alpha: 0.25))
                            : c.surfaceAlt,
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                      child: Text(
                        count.toString(),
                        style: context.textStyles.labelSmall?.copyWith(
                          color: active
                              ? (c.isDark
                                  ? const Color(0xFF231400)
                                  : Colors.white)
                              : c.textHint,
                        ),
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

  int _getFilterCount(String filter) {
    if (filter == 'الكل') return _notifications.length;
    return _notifications.where((n) => n['type'] == filter).length;
  }

  Widget _buildNotificationsList(BuildContext context) {
    final AppColors c = context.appColors;
    final filteredNotifications = _notifications.where((notification) {
      if (_selectedFilter == 'الكل') return true;
      return notification['type'] == _selectedFilter;
    }).toList();

    if (filteredNotifications.isEmpty) {
      return const AppEmptyState(
        title: 'لا توجد إشعارات',
        message: 'ستظهر هنا جميع الإشعارات والتحديثات الجديدة',
        icon: Icons.notifications_off_rounded,
      );
    }

    final groupedNotifications = <String, List<Map<String, dynamic>>>{};
    for (var notification in filteredNotifications) {
      final date = notification['date'] as String;
      groupedNotifications
          .putIfAbsent(date, () => <Map<String, dynamic>>[])
          .add(
            notification,
          );
    }

    return ListView.builder(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.md,
      ),
      physics: const BouncingScrollPhysics(),
      itemCount: groupedNotifications.keys.length,
      itemBuilder: (context, index) {
        final date = groupedNotifications.keys.elementAt(index);
        final notifications = groupedNotifications[date]!;
        final isToday = date == 'اليوم';

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isToday ? c.warning : c.textHint,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    date,
                    style: context.textStyles.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: isToday ? c.textPrimary : c.textHint,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Divider(color: c.divider)),
                ],
              ),
            ),
            ...notifications.map(
              (notification) => _buildNotificationItem(context, notification),
            ),
            const SizedBox(height: AppSpacing.xxs),
          ],
        );
      },
    );
  }

  Widget _buildNotificationItem(
    BuildContext context,
    Map<String, dynamic> notification,
  ) {
    final AppColors c = context.appColors;
    final bool isRead = notification['isRead'] as bool;
    final IconData icon = _getNotificationIcon(notification['type'] as String);
    final Color color = _getNotificationColor(
      context,
      notification['type'] as String,
    );
    final bool hasAction = notification['action'] != null;

    return Dismissible(
      key: ValueKey<String>(notification['id'] as String),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _dismissNotification(notification),
      background: Container(
        margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
        decoration: BoxDecoration(
          color: c.danger,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: const Icon(Icons.delete_rounded, size: 22, color: Colors.white),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
        child: AppCard(
          padding: EdgeInsets.zero,
          onTap: () {
            if (!isRead) {
              setState(() => notification['isRead'] = true);
            }
          },
          color: isRead ? c.surface : c.primarySoft,
          borderColor: isRead ? c.divider : c.primary.withValues(alpha: 0.28),
          semanticLabel: notification['title'] as String,
          child: Stack(
            children: <Widget>[
              if (!isRead)
                PositionedDirectional(
                  top: 0,
                  bottom: 0,
                  start: 0,
                  child: Container(width: 4, color: c.warning),
                ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: color, size: 21),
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
                                  style:
                                      context.textStyles.titleSmall?.copyWith(
                                    fontWeight: isRead
                                        ? FontWeight.w700
                                        : FontWeight.w800,
                                  ),
                                ),
                              ),
                              if (!isRead)
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: c.warning,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            notification['message'] as String,
                            style: context.textStyles.bodySmall?.copyWith(
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xxs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: <Widget>[
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 13,
                                    color: c.textHint,
                                  ),
                                  const SizedBox(width: AppSpacing.xxs),
                                  Text(
                                    notification['time'] as String,
                                    style:
                                        context.textStyles.bodySmall?.copyWith(
                                      color: c.textHint,
                                    ),
                                  ),
                                ],
                              ),
                              if (hasAction)
                                TextButton.icon(
                                  onPressed: () => _runAction(
                                    notification['action'] as String,
                                  ),
                                  style: TextButton.styleFrom(
                                    backgroundColor: c.warningSoft,
                                    foregroundColor: c.warning,
                                    minimumSize: const Size(44, 44),
                                    padding:
                                        const EdgeInsetsDirectional.symmetric(
                                      horizontal: AppSpacing.sm,
                                    ),
                                  ),
                                  icon: Directionality.of(context) ==
                                          TextDirection.rtl
                                      ? const Icon(
                                          Icons.arrow_back_rounded,
                                          size: 15,
                                        )
                                      : const Icon(
                                          Icons.arrow_forward_rounded,
                                          size: 15,
                                        ),
                                  label: Text(notification['action'] as String),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'students':
        return Icons.person_add_rounded;
      case 'courses':
        return Icons.menu_book_rounded;
      case 'system':
        return Icons.system_update_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  Color _getNotificationColor(BuildContext context, String type) {
    final AppColors c = context.appColors;
    switch (type) {
      case 'students':
        return c.success;
      case 'courses':
        return c.primary;
      case 'system':
        return c.warning;
      default:
        return c.textSecondary;
    }
  }

  void _markAllAsRead() {
    setState(() {
      for (var notification in _notifications) {
        notification['isRead'] = true;
      }
    });
    AppSnack.success(context, 'تم تحديد جميع الإشعارات كمقروءة');
  }

  void _dismissNotification(Map<String, dynamic> notification) {
    setState(() {
      _notifications.removeWhere((n) => n['id'] == notification['id']);
    });
    AppSnack.info(context, 'تم حذف إشعار "${notification['title']}"');
  }

  void _runAction(String action) {
    AppSnack.info(context, 'تنفيذ: $action');
  }
}
