import 'package:flutter/material.dart';

import 'package:nextstep_ai_app/core/helpers/hive_storage.dart';
import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_dialogs.dart';
import 'package:nextstep_ai_app/core/widgets/app_form.dart';
import 'package:nextstep_ai_app/core/widgets/app_page_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_responsive.dart';
import 'package:nextstep_ai_app/core/widgets/app_snack.dart';
import 'package:nextstep_ai_app/core/widgets/app_states.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';
import 'package:nextstep_ai_app/features/admin/ui/widgets/admin_widgets.dart';

class AdminNotificationsScreen extends StatefulWidget {
  const AdminNotificationsScreen({super.key});

  @override
  State<AdminNotificationsScreen> createState() =>
      _AdminNotificationsScreenState();
}

class _AdminNotificationsScreenState extends State<AdminNotificationsScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedTab = 'الكل';

  int _totalNotifications = 0;
  int _unreadCount = 0;
  int _sentCount = 0;
  int _readCount = 0;

  List<Map<String, dynamic>> _notifications = <Map<String, dynamic>>[];

  static const List<String> _tabs = <String>[
    'الكل',
    'غير مقروء',
    'مقروء',
    'مرسلة',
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
      final dynamic cached =
          await HiveStorage.getData('notifications_cache', 'notifications');
      final List<Map<String, dynamic>> notifications = cached is List
          ? List<Map<String, dynamic>>.from(cached)
          : <Map<String, dynamic>>[];

      if (!mounted) return;
      setState(() {
        _notifications = notifications;
        _updateStats();
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _notifications = <Map<String, dynamic>>[];
        _isLoading = false;
        _errorMessage = 'تعذّر تحميل الإشعارات. حاول مرة أخرى.';
      });
    }
  }

  void _updateStats() {
    _totalNotifications = _notifications.length;
    _unreadCount = _notifications.where((Map<String, dynamic> n) {
      return n['status'] == 'غير مقروء';
    }).length;
    _sentCount = _notifications.where((Map<String, dynamic> n) {
      return n['status'] == 'مرسلة';
    }).length;
    _readCount = _notifications.where((Map<String, dynamic> n) {
      return n['status'] == 'مقروء';
    }).length;
  }

  List<Map<String, dynamic>> get _filteredNotifications {
    return switch (_selectedTab) {
      'غير مقروء' => _notifications
          .where((Map<String, dynamic> n) => n['status'] == 'غير مقروء')
          .toList(),
      'مقروء' => _notifications
          .where((Map<String, dynamic> n) => n['status'] == 'مقروء')
          .toList(),
      'مرسلة' => _notifications
          .where((Map<String, dynamic> n) => n['status'] == 'مرسلة')
          .toList(),
      _ => _notifications,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final List<Map<String, dynamic>> filtered = _filteredNotifications;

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
                title: 'الإشعارات',
                subtitle: 'إدارة الرسائل والتحديثات الموجهة للمستخدمين',
                expandedHeight: 132,
                actions: <Widget>[
                  IconButton(
                    tooltip: 'تحديد الكل كمقروء',
                    onPressed: _markAllAsRead,
                    icon: Icon(Icons.done_all_rounded, color: c.onPrimary),
                  ),
                  IconButton(
                    tooltip: 'إنشاء إشعار',
                    onPressed: _showComposeSheet,
                    icon: Icon(Icons.add_rounded, color: c.onPrimary),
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
                      title: 'تعذّر تحميل الإشعارات',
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
              SliverToBoxAdapter(child: _buildTabs(c)),
              if (_isLoading)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppLoadingState(message: 'جارٍ تحميل الإشعارات...'),
                )
              else if (filtered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: AppEmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: _selectedTab == 'الكل'
                        ? 'لا توجد إشعارات'
                        : 'لا توجد نتائج',
                    message: _selectedTab == 'الكل'
                        ? 'أنشئ أول إشعار للتواصل مع المستخدمين.'
                        : 'جرّب تبويباً آخر لعرض إشعارات مختلفة.',
                    actionLabel: _selectedTab == 'الكل' ? 'إشعار جديد' : null,
                    onAction: _selectedTab == 'الكل' ? _showComposeSheet : null,
                  ),
                )
              else
                SliverToBoxAdapter(
                  child: AppPageBody(
                    padding: EdgeInsets.fromLTRB(
                      context.pagePadding.horizontal / 2,
                      AppSpacing.xs,
                      context.pagePadding.horizontal / 2,
                      120,
                    ),
                    child: Column(
                      children: filtered
                          .map((Map<String, dynamic> n) => _buildCard(c, n))
                          .toList(),
                    ),
                  ),
                ),
            ],
          ),
        ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _showComposeSheet,
          icon: const Icon(Icons.edit_rounded),
          label: const Text('إشعار جديد'),
        ),
      ),
    );
  }

  Widget _buildStats(AppColors c) {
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
            value: '$_totalNotifications',
            icon: Icons.notifications_rounded,
            tone: c.info,
            soft: c.infoSoft,
          ),
          AdminStatCard(
            label: 'غير مقروء',
            value: '$_unreadCount',
            icon: Icons.mark_email_unread_outlined,
            tone: c.danger,
            soft: c.dangerSoft,
          ),
          AdminStatCard(
            label: 'مقروء',
            value: '$_readCount',
            icon: Icons.mark_email_read_outlined,
            tone: c.success,
            soft: c.successSoft,
          ),
          AdminStatCard(
            label: 'مرسلة',
            value: '$_sentCount',
            icon: Icons.send_rounded,
            tone: c.purple,
            soft: c.purpleSoft,
          ),
        ],
      ),
    );
  }

  Widget _buildTabs(AppColors c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xxs,
      ),
      child: AdminFilterChips(
        options: _tabs,
        selected: _selectedTab,
        onSelected: (String value) => setState(() => _selectedTab = value),
      ),
    );
  }

  (Color, Color) _typeTone(AppColors c, String type) {
    return switch (type) {
      'system' => (c.warning, c.warningSoft),
      'promotional' => (c.success, c.successSoft),
      'feature' => (c.purple, c.purpleSoft),
      _ => (c.info, c.infoSoft),
    };
  }

  IconData _typeIcon(String type) {
    return switch (type) {
      'system' => Icons.settings_rounded,
      'promotional' => Icons.campaign_rounded,
      'feature' => Icons.auto_awesome_rounded,
      _ => Icons.info_outline_rounded,
    };
  }

  String _typeLabel(String type) {
    return switch (type) {
      'system' => 'نظام',
      'promotional' => 'ترويجي',
      'feature' => 'ميزة جديدة',
      _ => 'عام',
    };
  }

  String _priorityLabel(String? priority) {
    return switch (priority) {
      'urgent' => 'عاجل',
      'high' => 'مهم',
      'medium' => 'متوسط',
      _ => 'عادي',
    };
  }

  AppBadgeTone _priorityTone(String? priority) {
    return switch (priority) {
      'urgent' => AppBadgeTone.danger,
      'high' => AppBadgeTone.warning,
      'medium' => AppBadgeTone.info,
      _ => AppBadgeTone.neutral,
    };
  }

  Widget _buildCard(AppColors c, Map<String, dynamic> notification) {
    final bool isUnread = notification['status'] == 'غير مقروء';
    final bool isSent = notification['status'] == 'مرسلة';
    final String type = (notification['type'] ?? 'general').toString();
    final (Color tone, Color soft) = _typeTone(c, type);

    return AppCard(
      margin: const EdgeInsets.only(bottom: AppSpacing.xs),
      borderColor: isUnread ? c.primary : null,
      onTap: () => _openNotification(notification),
      semanticLabel: (notification['title'] ?? 'إشعار').toString(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: soft,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(_typeIcon(type), color: tone, size: 20),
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
                            (notification['title'] ?? 'بدون عنوان').toString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textStyles.titleSmall?.copyWith(
                              color: c.textPrimary,
                              fontWeight:
                                  isUnread ? FontWeight.w800 : FontWeight.w700,
                            ),
                          ),
                        ),
                        if (isUnread)
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: c.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        AppBadge(
                          label: _typeLabel(type),
                          tone: _typeBadgeTone(type),
                          icon: _typeIcon(type),
                          dense: true,
                        ),
                        AppBadge(
                          label: _priorityLabel(
                            notification['priority']?.toString(),
                          ),
                          tone: _priorityTone(
                            notification['priority']?.toString(),
                          ),
                          dense: true,
                        ),
                        if (isSent)
                          const AppBadge(
                            label: 'مرسلة',
                            tone: AppBadgeTone.purple,
                            dense: true,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            (notification['message'] ?? '').toString(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.bodySmall?.copyWith(
              color: c.textSecondary,
              height: 1.55,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.md,
            runSpacing: 4,
            children: <Widget>[
              AdminMetaText(
                icon: Icons.schedule_rounded,
                label: (notification['sentAt'] ?? '-').toString(),
              ),
              AdminMetaText(
                icon: Icons.people_outline_rounded,
                label: (notification['target'] ?? 'الكل').toString(),
              ),
              AdminMetaText(
                icon: Icons.visibility_outlined,
                label:
                    '${notification['readBy'] ?? 0}/${notification['totalRecipients'] ?? 0}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  AppBadgeTone _typeBadgeTone(String type) {
    return switch (type) {
      'system' => AppBadgeTone.warning,
      'promotional' => AppBadgeTone.success,
      'feature' => AppBadgeTone.purple,
      _ => AppBadgeTone.info,
    };
  }

  Future<void> _markAllAsRead() async {
    if (_unreadCount == 0) {
      AppSnack.info(context, 'جميع الإشعارات مقروءة بالفعل');
      return;
    }

    final List<Map<String, dynamic>> updated =
        _notifications.map((Map<String, dynamic> n) {
      if (n['status'] == 'غير مقروء') {
        return <String, dynamic>{...n, 'status': 'مقروء'};
      }
      return n;
    }).toList();

    try {
      await HiveStorage.saveData(
        'notifications_cache',
        'notifications',
        updated,
      );
      if (!mounted) return;
      setState(() {
        _notifications = updated;
        _updateStats();
      });
      AppSnack.success(context, 'تم تحديد جميع الإشعارات كمقروءة');
    } catch (_) {
      if (mounted) {
        AppSnack.error(context, 'تعذّر تحديث حالة الإشعارات.');
      }
    }
  }

  Future<void> _markAsRead(Map<String, dynamic> notification) async {
    if (notification['status'] != 'غير مقروء') return;
    final List<Map<String, dynamic>> updated =
        _notifications.map((Map<String, dynamic> n) {
      if (n['id'] == notification['id']) {
        return <String, dynamic>{...n, 'status': 'مقروء'};
      }
      return n;
    }).toList();

    try {
      await HiveStorage.saveData(
        'notifications_cache',
        'notifications',
        updated,
      );
      if (!mounted) return;
      setState(() {
        _notifications = updated;
        _updateStats();
      });
    } catch (_) {}
  }

  void _openNotification(Map<String, dynamic> notification) {
    _markAsRead(notification);
    final String type = (notification['type'] ?? 'general').toString();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) => AdminDetailSheet(
        title: (notification['title'] ?? 'إشعار').toString(),
        subtitle: (notification['author'] ?? 'النظام').toString(),
        icon: _typeIcon(type),
        headerTrailing: AppBadge(
          label: _priorityLabel(notification['priority']?.toString()),
          tone: _priorityTone(notification['priority']?.toString()),
          dense: true,
        ),
        actions: <Widget>[
          AppSecondaryButton(
            label: 'إغلاق',
            fullWidth: false,
            onPressed: () => Navigator.pop(sheetContext),
          ),
        ],
        children: <Widget>[
          AppNoticeCard(
            title: _typeLabel(type),
            message: (notification['message'] ?? '').toString(),
            tone: _noticeToneFor(type),
            icon: _typeIcon(type),
          ),
          const SizedBox(height: AppSpacing.md),
          AdminInfoRow(
            label: 'الفئة المستهدفة',
            value: (notification['target'] ?? 'الكل').toString(),
            icon: Icons.people_outline_rounded,
          ),
          AdminInfoRow(
            label: 'الحالة',
            value: (notification['status'] ?? '-').toString(),
            icon: Icons.info_outline_rounded,
          ),
          AdminInfoRow(
            label: 'وقت الإرسال',
            value: (notification['sentAt'] ?? '-').toString(),
            icon: Icons.schedule_rounded,
          ),
          AdminInfoRow(
            label: 'المؤلف',
            value: (notification['author'] ?? 'النظام').toString(),
            icon: Icons.person_outline_rounded,
          ),
          AdminInfoRow(
            label: 'تمت القراءة',
            value:
                '${notification['readBy'] ?? 0} / ${notification['totalRecipients'] ?? 0}',
            icon: Icons.visibility_outlined,
          ),
        ],
      ),
    );
  }

  AppNoticeTone _noticeToneFor(String type) {
    return switch (type) {
      'system' => AppNoticeTone.warning,
      'promotional' => AppNoticeTone.success,
      'feature' => AppNoticeTone.info,
      _ => AppNoticeTone.neutral,
    };
  }

  Future<void> _showComposeSheet() async {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController messageController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    String target = 'الكل';
    String type = 'general';
    String priority = 'normal';
    bool isSending = false;

    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const AppSheetHeader(
                        title: 'إشعار جديد',
                        subtitle: 'سيُحفظ الإشعار محلياً ويظهر للمستخدمين',
                        icon: Icons.campaign_rounded,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: titleController,
                        label: 'عنوان الإشعار',
                        hint: 'مثال: تحديث جديد في المنصة',
                        icon: Icons.title_rounded,
                        textInputAction: TextInputAction.next,
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'الرجاء إدخال عنوان الإشعار';
                          }
                          return null;
                        },
                      ),
                      AppTextField(
                        controller: messageController,
                        label: 'نص الإشعار',
                        hint: 'اكتب محتوى الإشعار...',
                        icon: Icons.message_outlined,
                        maxLines: 4,
                        validator: (String? value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'الرجاء إدخال نص الإشعار';
                          }
                          return null;
                        },
                      ),
                      AppDropdownField<String>(
                        label: 'الفئة المستهدفة',
                        value: target,
                        icon: Icons.people_outline_rounded,
                        items: const <DropdownMenuItem<String>>[
                          DropdownMenuItem<String>(
                            value: 'الكل',
                            child: Text('الكل'),
                          ),
                          DropdownMenuItem<String>(
                            value: 'الطلاب',
                            child: Text('الطلاب'),
                          ),
                          DropdownMenuItem<String>(
                            value: 'الجامعات',
                            child: Text('الجامعات'),
                          ),
                          DropdownMenuItem<String>(
                            value: 'الإدارة',
                            child: Text('الإدارة'),
                          ),
                        ],
                        onChanged: (String? value) {
                          if (value != null) {
                            setSheetState(() => target = value);
                          }
                        },
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(
                            child: AppDropdownField<String>(
                              label: 'النوع',
                              value: type,
                              icon: Icons.category_outlined,
                              items: const <DropdownMenuItem<String>>[
                                DropdownMenuItem<String>(
                                  value: 'general',
                                  child: Text('عام'),
                                ),
                                DropdownMenuItem<String>(
                                  value: 'system',
                                  child: Text('نظام'),
                                ),
                                DropdownMenuItem<String>(
                                  value: 'promotional',
                                  child: Text('ترويجي'),
                                ),
                                DropdownMenuItem<String>(
                                  value: 'feature',
                                  child: Text('ميزة جديدة'),
                                ),
                              ],
                              onChanged: (String? value) {
                                if (value != null) {
                                  setSheetState(() => type = value);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: AppDropdownField<String>(
                              label: 'الأولوية',
                              value: priority,
                              icon: Icons.flag_outlined,
                              items: const <DropdownMenuItem<String>>[
                                DropdownMenuItem<String>(
                                  value: 'normal',
                                  child: Text('عادي'),
                                ),
                                DropdownMenuItem<String>(
                                  value: 'medium',
                                  child: Text('متوسط'),
                                ),
                                DropdownMenuItem<String>(
                                  value: 'high',
                                  child: Text('مهم'),
                                ),
                                DropdownMenuItem<String>(
                                  value: 'urgent',
                                  child: Text('عاجل'),
                                ),
                              ],
                              onChanged: (String? value) {
                                if (value != null) {
                                  setSheetState(() => priority = value);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: AppSecondaryButton(
                              label: 'إلغاء',
                              fullWidth: false,
                              onPressed: () => Navigator.pop(sheetContext),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: AppPrimaryButton(
                              label: 'إرسال',
                              icon: Icons.send_rounded,
                              loading: isSending,
                              onPressed: () async {
                                if (!(formKey.currentState?.validate() ??
                                    false)) {
                                  return;
                                }
                                setSheetState(() => isSending = true);
                                final int count = await _recipientCount(target);
                                final Map<String, dynamic> newNotification =
                                    <String, dynamic>{
                                  'id': DateTime.now()
                                      .millisecondsSinceEpoch
                                      .toString(),
                                  'title': titleController.text.trim(),
                                  'message': messageController.text.trim(),
                                  'type': type,
                                  'target': target,
                                  'priority': priority,
                                  'status': 'مرسلة',
                                  'sentAt': _formatNow(),
                                  'readBy': 0,
                                  'totalRecipients': count,
                                  'author': 'مدير النظام',
                                };

                                final List<Map<String, dynamic>> updated =
                                    <Map<String, dynamic>>[
                                  newNotification,
                                  ..._notifications,
                                ];
                                try {
                                  await HiveStorage.saveData(
                                    'notifications_cache',
                                    'notifications',
                                    updated,
                                  );
                                  if (!mounted || !sheetContext.mounted) {
                                    return;
                                  }
                                  setState(() {
                                    _notifications = updated;
                                    _updateStats();
                                  });
                                  AppSnack.success(
                                    sheetContext,
                                    'تم إرسال الإشعار بنجاح',
                                  );
                                  Navigator.pop(sheetContext);
                                } catch (_) {
                                  if (mounted && sheetContext.mounted) {
                                    setSheetState(() => isSending = false);
                                    AppSnack.error(
                                      sheetContext,
                                      'تعذّر حفظ الإشعار. حاول مرة أخرى.',
                                    );
                                  }
                                }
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
          },
        );
      },
    );

    titleController.dispose();
    messageController.dispose();
  }

  Future<int> _recipientCount(String target) async {
    if (target != 'الطلاب' && target != 'الجامعات' && target != 'الإدارة') {
      try {
        final dynamic cached =
            await HiveStorage.getData('users_cache', 'users');
        if (cached is List) return cached.length;
      } catch (_) {}
      return 0;
    }

    try {
      final dynamic cached = await HiveStorage.getData('users_cache', 'users');
      if (cached is List) {
        final String role = switch (target) {
          'الطلاب' => 'student',
          'الجامعات' => 'university',
          _ => 'admin',
        };
        return cached
            .whereType<Map>()
            .where((Map u) => u['role'] == role)
            .length;
      }
    } catch (_) {}
    return 0;
  }

  String _formatNow() {
    final DateTime now = DateTime.now();
    final String date =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final String time =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    return '$date $time';
  }
}
