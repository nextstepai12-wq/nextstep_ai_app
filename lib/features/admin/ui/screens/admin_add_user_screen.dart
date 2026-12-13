import 'package:flutter/material.dart';

import 'package:nextstep_ai_app/core/helpers/hive_storage.dart';
import 'package:nextstep_ai_app/core/networking/supabase_service.dart';
import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_form.dart';
import 'package:nextstep_ai_app/core/widgets/app_page_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_snack.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';

class AdminAddUserScreen extends StatefulWidget {
  final bool isEditing;
  final Map<String, dynamic>? userData;

  const AdminAddUserScreen({
    super.key,
    this.isEditing = false,
    this.userData,
  });

  @override
  State<AdminAddUserScreen> createState() => _AdminAddUserScreenState();
}

class _AdminAddUserScreenState extends State<AdminAddUserScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String _selectedRole = 'student';
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isSubmitting = false;

  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  static const List<_RoleOption> _roles = [
    _RoleOption(
      value: 'student',
      label: 'طالب',
      icon: Icons.school_rounded,
    ),
    _RoleOption(
      value: 'university',
      label: 'جامعة',
      icon: Icons.business_rounded,
    ),
    _RoleOption(
      value: 'admin',
      label: 'إدارة',
      icon: Icons.admin_panel_settings_rounded,
    ),
  ];

  @override
  void initState() {
    super.initState();

    if (widget.isEditing && widget.userData != null) {
      final data = widget.userData!;
      _nameController.text = (data['name'] ?? '').toString();
      _emailController.text = (data['email'] ?? '').toString();
      _selectedRole = (data['role'] ?? 'student').toString();
    }

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.04),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
    _animController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);

    final Map<String, dynamic> base =
        widget.isEditing && widget.userData != null
            ? Map<String, dynamic>.from(widget.userData!)
            : <String, dynamic>{};

    final Map<String, dynamic> user = <String, dynamic>{
      ...base,
      'id': base['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'role': _selectedRole,
      'email_confirmed': base['email_confirmed'] ?? false,
      'created_at': base['created_at'] ?? DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };

    try {
      final SupabaseService service = SupabaseService();
      if (!widget.isEditing) {
        await service.signUpWithEmail(
          email: user['email'] as String,
          password: _passwordController.text,
          fullName: user['name'] as String,
          role: _selectedRole,
        );
      }

      List<Map<String, dynamic>> cached = <Map<String, dynamic>>[];
      try {
        final dynamic stored =
            await HiveStorage.getData('users_cache', 'users');
        if (stored is List) {
          cached = List<Map<String, dynamic>>.from(stored);
        }
      } catch (_) {}

      cached.removeWhere(
        (Map<String, dynamic> item) =>
            item['id'].toString() == user['id'].toString(),
      );
      cached.insert(0, user);
      await HiveStorage.saveData('users_cache', 'users', cached);

      if (!mounted) return;
      AppSnack.success(
        context,
        widget.isEditing ? 'تم حفظ التعديلات بنجاح' : 'تم إنشاء الحساب بنجاح',
      );
      Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        AppSnack.error(context, 'تعذّر حفظ بيانات المستخدم. حاول مرة أخرى.');
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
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
          child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            AppSliverPageHeader(
              title: widget.isEditing
                  ? 'تعديل بيانات المستخدم'
                  : 'إضافة مستخدم جديد',
              subtitle: 'إدارة حساب المستخدم وصلاحياته',
              expandedHeight: 140,
            ),
            SliverToBoxAdapter(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Padding(
                    padding: context.pagePadding.copyWith(
                      top: AppSpacing.lg,
                      bottom: AppSpacing.xxl,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionLabel('الدور'),
                          const SizedBox(height: 10),
                          _buildRoleSelector(),
                          const SizedBox(height: 22),
                          _buildFormCard(),
                          const SizedBox(height: 28),
                          _buildSubmitButton(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: context.textStyles.labelLarge?.copyWith(
        color: context.appColors.textPrimary,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildRoleSelector() {
    final AppColors c = context.appColors;
    return Row(
      children: _roles.map((role) {
        final isSelected = _selectedRole == role.value;
        final Color roleColor = switch (role.value) {
          'university' => c.success,
          'admin' => c.purple,
          _ => c.info,
        };
        return Expanded(
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: role == _roles.last ? 0 : 10,
            ),
            child: Semantics(
              button: true,
              selected: isSelected,
              label: role.label,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _selectedRole = role.value),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? roleColor.withValues(alpha: 0.14)
                        : c.glassFill,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: isSelected ? roleColor : c.glassBorder,
                      width: isSelected ? 1.8 : 1.2,
                    ),
                    boxShadow: isSelected
                        ? <BoxShadow>[
                            BoxShadow(
                              color: c.shadow,
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ]
                        : const <BoxShadow>[],
                  ),
                  child: Column(
                    children: <Widget>[
                      Icon(
                        role.icon,
                        color: isSelected ? roleColor : c.textSecondary,
                        size: 24,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        role.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.textStyles.labelMedium?.copyWith(
                          fontWeight:
                              isSelected ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? roleColor : c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFormCard() {
    return AppFormSection(
      title: 'بيانات المستخدم',
      subtitle: 'الاسم والبريد الإلكتروني وكلمة المرور',
      icon: Icons.person_outline_rounded,
      children: <Widget>[
        AppTextField(
          controller: _nameController,
          label: 'الاسم الكامل',
          hint: 'مثال: أحمد محمد',
          icon: Icons.person_outline_rounded,
          textInputAction: TextInputAction.next,
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'الرجاء إدخال الاسم' : null,
        ),
        AppTextField(
          controller: _emailController,
          label: 'البريد الإلكتروني',
          hint: 'user@example.com',
          icon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          ltr: true,
          validator: (v) {
            if (v == null || v.isEmpty) {
              return 'الرجاء إدخال البريد الإلكتروني';
            }
            if (!v.contains('@') || !v.contains('.')) {
              return 'بريد إلكتروني غير صحيح';
            }
            return null;
          },
        ),
        AppTextField(
          controller: _passwordController,
          label: widget.isEditing ? 'كلمة مرور جديدة (اختياري)' : 'كلمة المرور',
          hint: widget.isEditing
              ? 'اتركها فارغة للإبقاء على القديمة'
              : '••••••••',
          icon: Icons.lock_outline_rounded,
          obscureText: _obscurePassword,
          ltr: true,
          suffixIcon: IconButton(
            tooltip:
                _obscurePassword ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
            icon: Icon(
              _obscurePassword
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
              color: context.appColors.textSecondary,
              size: 20,
            ),
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
          ),
          validator: (v) {
            if (widget.isEditing && (v == null || v.isEmpty)) return null;
            if (v == null || v.isEmpty) return 'الرجاء إدخال كلمة المرور';
            if (v.length < 6) return 'يجب أن تكون 6 أحرف على الأقل';
            return null;
          },
        ),
        AppTextField(
          controller: _confirmPasswordController,
          label: 'تأكيد كلمة المرور',
          hint: '••••••••',
          icon: Icons.lock_outline_rounded,
          obscureText: _obscureConfirm,
          ltr: true,
          suffixIcon: IconButton(
            tooltip:
                _obscureConfirm ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
            icon: Icon(
              _obscureConfirm
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
              color: context.appColors.textSecondary,
              size: 20,
            ),
            onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
          ),
          validator: (v) {
            if (widget.isEditing && _passwordController.text.isEmpty) {
              return null;
            }
            if (v != _passwordController.text) {
              return 'كلمتا المرور غير متطابقتين';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return AppPrimaryButton(
      label: widget.isEditing ? 'حفظ التعديلات' : 'إنشاء الحساب',
      icon: Icons.check_circle_outline_rounded,
      loading: _isSubmitting,
      onPressed: _submit,
    );
  }
}

class _RoleOption {
  final String value;
  final String label;
  final IconData icon;

  const _RoleOption({
    required this.value,
    required this.label,
    required this.icon,
  });
}
