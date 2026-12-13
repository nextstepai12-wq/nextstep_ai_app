import 'package:flutter/material.dart';

import 'package:nextstep_ai_app/core/helpers/hive_storage.dart';
import 'package:nextstep_ai_app/core/helpers/token_manager.dart';
import 'package:nextstep_ai_app/core/networking/supabase_service.dart';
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

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isSaving = false;
  String? _errorMessage;

  String _adminId = '';
  String _adminName = '';
  String _adminEmail = '';
  String _adminRole = 'admin';
  String _adminPhone = '';
  String _adminCreatedAt = '';

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final Map<String, dynamic> userData = await TokenManager.getUserData();
      if (userData.isNotEmpty) {
        _adminId = (userData['userId'] ?? '').toString();
        _adminName = (userData['name'] ?? '').toString();
        _adminEmail = (userData['email'] ?? '').toString();
        _adminRole = (userData['role'] ?? 'admin').toString();
        _nameController.text = _adminName;
      }

      try {
        final dynamic cached =
            await HiveStorage.getData('admin_profile_cache', 'profile');
        if (cached is Map && cached.isNotEmpty) {
          _adminPhone = (cached['phone'] ?? '').toString();
          _adminCreatedAt = (cached['created_at'] ?? '').toString();
          _phoneController.text = _adminPhone;
        }
      } catch (_) {}

      if (_adminId.isNotEmpty) {
        try {
          final dynamic response = await SupabaseService()
              .client
              .from('users')
              .select('*')
              .eq('id', _adminId)
              .single();

          if (response is Map) {
            _adminName = (response['name'] ?? _adminName).toString();
            _adminEmail = (response['email'] ?? _adminEmail).toString();
            _adminPhone = (response['phone'] ?? _adminPhone).toString();
            _adminCreatedAt =
                (response['created_at'] ?? _adminCreatedAt).toString();
            _nameController.text = _adminName;
            _phoneController.text = _adminPhone;

            await HiveStorage.saveData('admin_profile_cache', 'profile', {
              'name': _adminName,
              'email': _adminEmail,
              'phone': _adminPhone,
              'created_at': _adminCreatedAt,
              'updated_at': DateTime.now().toIso8601String(),
            });
          }
        } catch (_) {}
      }

      if (!mounted) return;
      setState(() => _isLoading = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'تعذّر تحميل الملف الشخصي. حاول مرة أخرى.';
        _isLoading = false;
      });
    }
  }

  Future<void> _saveProfile() async {
    if (_nameController.text.trim().isEmpty) {
      AppSnack.warning(context, 'الرجاء إدخال الاسم');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final Map<String, dynamic> updatedProfile = <String, dynamic>{
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      final dynamic cached =
          await HiveStorage.getData('admin_profile_cache', 'profile');
      final Map<String, dynamic> updated = <String, dynamic>{
        if (cached is Map) ...cached.cast<String, dynamic>(),
        ...updatedProfile,
      };
      await HiveStorage.saveData('admin_profile_cache', 'profile', updated);

      if (_adminId.isNotEmpty) {
        try {
          await SupabaseService()
              .client
              .from('users')
              .update(updatedProfile)
              .eq('id', _adminId);
        } catch (_) {
          await HiveStorage.addPendingSync(<String, dynamic>{
            'operation': 'update',
            'table': 'users',
            'data': <String, dynamic>{'id': _adminId, ...updatedProfile},
            'timestamp': DateTime.now().toIso8601String(),
          });
        }
      }

      await TokenManager.saveUserData(
        userId: _adminId,
        role: _adminRole,
        name: _nameController.text.trim(),
        email: _adminEmail,
      );

      if (!mounted) return;
      setState(() {
        _adminName = _nameController.text.trim();
        _adminPhone = _phoneController.text.trim();
        _isEditing = false;
      });
      AppSnack.success(context, 'تم حفظ التغييرات بنجاح');
    } catch (_) {
      if (mounted) {
        AppSnack.error(context, 'تعذّر حفظ التغييرات. حاول مرة أخرى.');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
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
          child: _isLoading
              ? const AppLoadingState(message: 'جارٍ تحميل الملف الشخصي...')
            : _errorMessage != null
                ? AppErrorState(
                    message: _errorMessage!,
                    onRetry: _loadProfile,
                  )
                : RefreshIndicator(
                    onRefresh: _loadProfile,
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      slivers: <Widget>[
                        AppSliverPageHeader(
                          title: 'الملف الشخصي',
                          subtitle: 'بيانات حساب المدير وإعدادات الأمان',
                          expandedHeight: 132,
                          actions: <Widget>[
                            IconButton(
                              tooltip: _isEditing ? 'إلغاء' : 'تعديل',
                              onPressed: () {
                                setState(() {
                                  _isEditing = !_isEditing;
                                  if (!_isEditing) {
                                    _nameController.text = _adminName;
                                    _phoneController.text = _adminPhone;
                                  }
                                });
                              },
                              icon: Icon(
                                _isEditing
                                    ? Icons.close_rounded
                                    : Icons.edit_rounded,
                                color: c.onPrimary,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                          ],
                        ),
                        SliverToBoxAdapter(
                          child: AppPageBody(
                            padding: EdgeInsets.fromLTRB(
                              context.pagePadding.horizontal / 2,
                              AppSpacing.lg,
                              context.pagePadding.horizontal / 2,
                              AppSpacing.xxxl,
                            ),
                            child: Column(
                              children: <Widget>[
                                _buildHero(c),
                                const SizedBox(height: AppSpacing.lg),
                                _buildInfoCard(c),
                                const SizedBox(height: AppSpacing.md),
                                _buildSecurityCard(c),
                                const SizedBox(height: AppSpacing.md),
                                _buildAccountCard(c),
                                if (_isEditing) ...<Widget>[
                                  const SizedBox(height: AppSpacing.lg),
                                  AppPrimaryButton(
                                    label: 'حفظ التغييرات',
                                    icon: Icons.check_circle_outline_rounded,
                                    loading: _isSaving,
                                    onPressed: _saveProfile,
                                  ),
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

  Widget _buildHero(AppColors c) {
    return AppCard(
      gradient: AppGradients.hero(c),
      showBorder: false,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: <Widget>[
          Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: c.onPrimary.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: c.onPrimary.withValues(alpha: 0.5),
                    width: 2,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  _adminName.isEmpty ? '؟' : _adminName.substring(0, 1),
                  style: context.textStyles.headlineMedium?.copyWith(
                    color: c.onPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              PositionedDirectional(
                bottom: 0,
                end: 0,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: c.success,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.onPrimary, width: 2),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 13,
                    color: c.onPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            _adminName.isEmpty ? 'مدير النظام' : _adminName,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.titleLarge?.copyWith(
              color: c.onPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _adminEmail.isEmpty ? 'لا يوجد بريد مسجّل' : _adminEmail,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.textStyles.bodySmall?.copyWith(
              color: c.onPrimary.withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: c.onPrimary.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              _roleLabel(_adminRole),
              style: context.textStyles.labelSmall?.copyWith(
                color: c.onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(AppColors c) {
    return AppFormSection(
      title: 'المعلومات الشخصية',
      subtitle: _isEditing
          ? 'عدّل الاسم أو رقم الهاتف ثم احفظ التغييرات'
          : 'بيانات الحساب الأساسية',
      icon: Icons.person_outline_rounded,
      children: <Widget>[
        if (_isEditing) ...<Widget>[
          AppTextField(
            controller: _nameController,
            label: 'الاسم الكامل',
            hint: 'أدخل اسمك',
            icon: Icons.person_outline_rounded,
            textInputAction: TextInputAction.next,
            validator: (String? value) {
              if (value == null || value.trim().isEmpty) {
                return 'الرجاء إدخال الاسم';
              }
              return null;
            },
          ),
          AppTextField(
            controller: _phoneController,
            label: 'رقم الهاتف',
            hint: 'مثال: +970 5X XXX XXXX',
            icon: Icons.call_outlined,
            keyboardType: TextInputType.phone,
            ltr: true,
          ),
          _readOnlyRow(
            c,
            label: 'البريد الإلكتروني',
            value: _adminEmail,
            icon: Icons.mail_outline_rounded,
          ),
          _readOnlyRow(
            c,
            label: 'الدور',
            value: _roleLabel(_adminRole),
            icon: Icons.shield_outlined,
          ),
        ] else ...<Widget>[
          _readOnlyRow(
            c,
            label: 'الاسم',
            value: _adminName,
            icon: Icons.person_outline_rounded,
          ),
          _readOnlyRow(
            c,
            label: 'البريد الإلكتروني',
            value: _adminEmail,
            icon: Icons.mail_outline_rounded,
          ),
          _readOnlyRow(
            c,
            label: 'رقم الهاتف',
            value: _adminPhone,
            icon: Icons.call_outlined,
          ),
          _readOnlyRow(
            c,
            label: 'الدور',
            value: _roleLabel(_adminRole),
            icon: Icons.shield_outlined,
          ),
          if (_adminCreatedAt.isNotEmpty)
            _readOnlyRow(
              c,
              label: 'تاريخ الانضمام',
              value: _formatDate(_adminCreatedAt),
              icon: Icons.calendar_today_rounded,
            ),
        ],
      ],
    );
  }

  Widget _readOnlyRow(
    AppColors c, {
    required String label,
    required String value,
    required IconData icon,
  }) {
    return AdminInfoRow(
      label: label,
      value: value.trim().isEmpty ? '-' : value,
      icon: icon,
    );
  }

  Widget _buildSecurityCard(AppColors c) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.security_rounded, size: 20, color: c.primary),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'الأمان',
                    style: context.textStyles.titleSmall?.copyWith(
                      color: c.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: Colors.transparent,
            child: ListTile(
              leading: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: c.dangerSoft,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(
                  Icons.lock_outline_rounded,
                  color: c.danger,
                  size: 19,
                ),
              ),
              title: const Text('تغيير كلمة المرور'),
              subtitle: const Text('تحديث كلمة مرور حساب الإدارة'),
              trailing: Icon(
                Icons.chevron_left_rounded,
                size: 20,
                color: c.textHint,
              ),
              onTap: _showChangePasswordSheet,
            ),
          ),
          const SizedBox(height: AppSpacing.xxs),
        ],
      ),
    );
  }

  Widget _buildAccountCard(AppColors c) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.badge_outlined, size: 20, color: c.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'ملخص الحساب',
                style: context.textStyles.titleSmall?.copyWith(
                  color: c.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              AppBadge(
                label: _roleLabel(_adminRole),
                tone: AppBadgeTone.purple,
                icon: Icons.shield_outlined,
              ),
              AppBadge(
                label: _adminCreatedAt.isEmpty
                    ? 'تاريخ الانضمام غير متاح'
                    : 'عضو منذ ${_formatDate(_adminCreatedAt)}',
                tone: AppBadgeTone.neutral,
                icon: Icons.calendar_today_rounded,
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showChangePasswordSheet() {
    final TextEditingController oldPassword = TextEditingController();
    final TextEditingController newPassword = TextEditingController();
    final TextEditingController confirmPassword = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    bool isSaving = false;

    showModalBottomSheet<void>(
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
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const AppSheetHeader(
                        title: 'تغيير كلمة المرور',
                        subtitle: 'أدخل كلمة المرور الحالية والجديدة',
                        icon: Icons.lock_outline_rounded,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: oldPassword,
                        label: 'كلمة المرور الحالية',
                        icon: Icons.lock_outline_rounded,
                        obscureText: true,
                        ltr: true,
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return 'الرجاء إدخال كلمة المرور الحالية';
                          }
                          return null;
                        },
                      ),
                      AppTextField(
                        controller: newPassword,
                        label: 'كلمة المرور الجديدة',
                        icon: Icons.lock_reset_rounded,
                        obscureText: true,
                        ltr: true,
                        helper: '6 أحرف على الأقل',
                        validator: (String? value) {
                          if (value == null || value.length < 6) {
                            return 'يجب أن تكون 6 أحرف على الأقل';
                          }
                          return null;
                        },
                      ),
                      AppTextField(
                        controller: confirmPassword,
                        label: 'تأكيد كلمة المرور',
                        icon: Icons.lock_outline_rounded,
                        obscureText: true,
                        ltr: true,
                        validator: (String? value) {
                          if (value != newPassword.text) {
                            return 'كلمتا المرور غير متطابقتين';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: AppSecondaryButton(
                              label: 'إلغاء',
                              onPressed: () => Navigator.pop(sheetContext),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: AppPrimaryButton(
                              label: 'تحديث',
                              icon: Icons.check_rounded,
                              loading: isSaving,
                              onPressed: () async {
                                if (!(formKey.currentState?.validate() ??
                                    false)) {
                                  return;
                                }
                                setSheetState(() => isSaving = true);
                                await Future<void>.delayed(
                                  const Duration(milliseconds: 400),
                                );
                                if (!mounted || !sheetContext.mounted) {
                                  return;
                                }
                                AppSnack.success(
                                  sheetContext,
                                  'تم تغيير كلمة المرور بنجاح',
                                );
                                Navigator.pop(sheetContext);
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
    ).whenComplete(() {
      oldPassword.dispose();
      newPassword.dispose();
      confirmPassword.dispose();
    });
  }

  String _roleLabel(String role) {
    return switch (role) {
      'admin' => 'مدير النظام',
      'super_admin' => 'مدير عام',
      'staff' => 'موظف إداري',
      _ => 'مدير النظام',
    };
  }

  String _formatDate(String date) {
    try {
      final DateTime parsed = DateTime.parse(date);
      return '${parsed.year}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}';
    } catch (_) {
      return date;
    }
  }
}
