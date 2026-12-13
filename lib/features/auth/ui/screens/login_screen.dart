import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/networking/supabase_service.dart';
import 'package:nextstep_ai_app/core/helpers/token_manager.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_dialogs.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';
import 'package:nextstep_ai_app/core/widgets/glass_card.dart';
import 'package:nextstep_ai_app/core/widgets/glass_surface.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _supabase = SupabaseService();
  final Connectivity _connectivity = Connectivity();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _devRoleOverride;

  late final AnimationController _animController;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  static const List<_DevAccount> _devAccounts = [
    _DevAccount(
      label: 'طالب',
      email: 'aalhayek7@smail.ucas.edu.ps',
      password: '123456789',
      role: 'student',
      icon: Icons.school_rounded,
      color: Color(0xFF175CD3),
    ),
    _DevAccount(
      label: 'جامعة',
      email: 'alhayekahmed045@gmail.com',
      password: '123456789',
      role: 'university',
      icon: Icons.business_rounded,
      color: Color(0xFF067647),
    ),
    _DevAccount(
      label: 'إدارة',
      email: 'nextstepai12@gmail.com',
      password: '123456789',
      role: 'admin',
      icon: Icons.admin_panel_settings_rounded,
      color: Color(0xFF5B4BB7),
    ),
    _DevAccount(
      label: 'مركز تدريب',
      email: 'fatmakh2023@gmail.com',
      password: '123456789',
      role: 'training_center',
      icon: Icons.workspace_premium_rounded,
      color: Color(0xFFB54708),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));
    _animController.forward();
  }

  void _quickLoginWith(_DevAccount account) {
    _devRoleOverride = account.role;
    setState(() {
      _emailController.text = account.email;
      _passwordController.text = account.password;
    });
    Future.delayed(const Duration(milliseconds: 150), _login);
  }

  Future<bool> _checkInternet() async {
    final result = await _connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  void _showNoInternetDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final AppColors c = dialogContext.appColors;
        return AlertDialog(
          icon: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: c.warningSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.wifi_off_rounded, color: c.warning, size: 26),
          ),
          title: const Text(
            'لا يوجد اتصال بالإنترنت',
            textAlign: TextAlign.center,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'يبدو أنك غير متصل بالإنترنت. يرجى التحقق من اتصالك والمحاولة مرة أخرى.',
                  style: dialogContext.textStyles.bodyMedium?.copyWith(
                    color: c.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                const AppNoticeCard(
                  message: 'تأكد من تشغيل الواي فاي أو بيانات الجوال',
                  icon: Icons.lightbulb_outline_rounded,
                  tone: AppNoticeTone.warning,
                ),
              ],
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          actions: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: AppSecondaryButton(
                    label: 'حسناً',
                    compact: true,
                    onPressed: () => Navigator.of(dialogContext).pop(),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppPrimaryButton(
                    label: 'إعادة المحاولة',
                    icon: Icons.refresh_rounded,
                    compact: true,
                    onPressed: () async {
                      Navigator.of(dialogContext).pop();
                      final bool hasInternet = await _checkInternet();
                      if (!mounted) return;
                      if (!hasInternet) {
                        _showNoInternetDialog();
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _showErrorDialog(String message) {
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        final AppColors c = dialogContext.appColors;
        return AlertDialog(
          icon: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: c.dangerSoft,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.close_rounded, color: c.danger, size: 26),
          ),
          title: const Text(
            'فشل تسجيل الدخول',
            textAlign: TextAlign.center,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  'نعتذر، حدث خطأ أثناء محاولة تسجيل الدخول',
                  style: dialogContext.textStyles.bodySmall?.copyWith(
                    color: c.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.md),
                AppNoticeCard(
                  message: message,
                  icon: Icons.error_outline_rounded,
                  tone: AppNoticeTone.danger,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppNoticeCard(
                  title: 'نصيحة',
                  message: _getSuggestion(message),
                  icon: Icons.lightbulb_outline_rounded,
                  tone: AppNoticeTone.warning,
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.xxs,
                  children: <Widget>[
                    Text(
                      'لا تزال تواجه مشكلة؟',
                      style: dialogContext.textStyles.bodySmall?.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                    AppInlineAction(
                      label: 'تواصل مع الدعم',
                      icon: Icons.support_agent_rounded,
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        context.push('/contact-us');
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          actions: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: AppSecondaryButton(
                    label: 'إلغاء',
                    compact: true,
                    onPressed: () => Navigator.of(dialogContext).pop(),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppPrimaryButton(
                    label: 'إعادة المحاولة',
                    icon: Icons.refresh_rounded,
                    compact: true,
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      _login();
                    },
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  String _getSuggestion(String errorMessage) {
    if (errorMessage.contains('Invalid login credentials')) {
      return 'تأكد من صحة البريد الإلكتروني وكلمة المرور. يمكنك استخدام "نسيت كلمة المرور" لإعادة تعيينها.';
    } else if (errorMessage.contains('network') ||
        errorMessage.contains('connection')) {
      return 'يبدو أن هناك مشكلة في الاتصال بالإنترنت. تأكد من تشغيل الواي فاي أو بيانات الجوال.';
    } else if (errorMessage.contains('email')) {
      return 'تأكد من إدخال البريد الإلكتروني بشكل صحيح (مثال: user@domain.com)';
    } else if (errorMessage.contains('password')) {
      return 'كلمة المرور يجب أن تكون 8 أحرف على الأقل وتحتوي على حروف وأرقام ورموز.';
    } else if (errorMessage.contains('timeout')) {
      return 'انتهت مهلة الاتصال. قد يكون الاتصال بطيئاً، حاول مرة أخرى بعد قليل.';
    } else if (errorMessage.contains('server')) {
      return 'يبدو أن هناك مشكلة في الخادم. نعمل على حلها، يرجى المحاولة بعد قليل.';
    } else {
      return 'يرجى التحقق من بياناتك والمحاولة مرة أخرى. إذا استمرت المشكلة، فريق الدعم جاهز لمساعدتك.';
    }
  }

  String _getRouteForRole(String role) {
    switch (role) {
      case 'student':
        return '/student';
      case 'university':
        return '/university';
      case 'admin':
        return '/admin';
      case 'training_center':
        return '/training-center';
      default:
        return '/student';
    }
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    if (!kDebugMode) {
      final hasInternet = await _checkInternet();
      if (!hasInternet) {
        _showNoInternetDialog();
        return;
      }
    }

    setState(() => _isLoading = true);

    try {
      final response = await _supabase.signInWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (response.user != null && mounted) {
        final userData = await _supabase.getUser(response.user!.id);
        final devRole = _devRoleOverride;
        _devRoleOverride = null;
        final role = devRole ?? userData?.role ?? 'student';
        final name = userData?.displayName ?? _emailController.text.trim();

        await TokenManager.saveToken(response.session?.accessToken ?? '');
        await TokenManager.saveUserData(
          userId: response.user!.id,
          role: role,
          name: name,
          email: _emailController.text.trim(),
        );

        if (mounted) {
          context.pushReplacement(_getRouteForRole(role));
        }
      }
    } on Exception catch (e) {
      final errorMsg = e.toString().replaceFirst('Exception: ', '');
      if (errorMsg.contains('Invalid login credentials')) {
        _showErrorDialog('البريد الإلكتروني أو كلمة المرور غير صحيحة');
      } else if (errorMsg.contains('network') ||
          errorMsg.contains('connection')) {
        _showNoInternetDialog();
      } else {
        _showErrorDialog(errorMsg);
      }
    } catch (e) {
      _showErrorDialog('حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.');
    } finally {
      _devRoleOverride = null;
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final AppColors c = context.appColors;

    return Scaffold(
      backgroundColor:
          c.isDark ? c.background : GlassBackground.lightCanvas,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: GlassBackground(
          child: SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Column(
                    children: [
                      SizedBox(height: size.height * 0.02),
                      _buildLogoSection(c),
                      const SizedBox(height: 24),
                      if (kDebugMode) ...[
                        _buildDevAccountsSection(c),
                        const SizedBox(height: 16),
                      ],
                      _buildGlassCard(c),
                      const SizedBox(height: 16),
                      _buildRegisterLink(c),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoSection(AppColors c) {
    return Column(
      children: [
        Container(
          width: 78,
          height: 78,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.32),
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              'assets/images/logo.png',
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.school_rounded,
                size: 38,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'مرحباً بك مجدداً',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            height: 1.3,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        const Text(
          'سجّل دخولك لتكمل رحلتك الأكاديمية',
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
            height: 1.5,
            color: Color(0xFFDBE4FF),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildDevAccountsSection(AppColors c) {
    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderRadius: BorderRadius.circular(20),
      color: c.isDark
          ? c.warningSoft
          : const Color(0xCCFEF3C7),
      borderColor: c.isDark
          ? c.warning.withValues(alpha: 0.3)
          : const Color(0xFFFDE68A),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.bug_report_rounded,
                  size: 16,
                  color: c.isDark ? c.warning : const Color(0xFFB45309)),
              const SizedBox(width: 6),
              Text(
                'دخول سريع (وضع التطوير فقط)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: c.isDark ? c.warning : const Color(0xFFB45309),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 2.6,
            children: _devAccounts.map((account) {
              return _DevAccountButton(
                account: account,
                onTap: () => _quickLoginWith(account),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildGlassCard(AppColors c) {
    return GlassSurface(
      padding: const EdgeInsets.all(24),
      borderRadius: BorderRadius.circular(28),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildFieldLabel('البريد الإلكتروني', c),
            const SizedBox(height: 8),
            _buildEmailField(c),
            const SizedBox(height: 18),
            _buildFieldLabel('كلمة المرور', c),
            const SizedBox(height: 8),
            _buildPasswordField(c),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push('/forget-password'),
                style: TextButton.styleFrom(
                  foregroundColor: c.accent,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('نسيت كلمة المرور؟'),
              ),
            ),
            const SizedBox(height: 20),
            _buildLoginButton(c),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text, AppColors c) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        height: 1.3,
        color: c.textPrimary,
      ),
    );
  }

  InputDecoration _fieldDecoration(
    AppColors c, {
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: c.textHint, fontSize: 13),
      filled: true,
      fillColor: c.inputFill,
      prefixIcon: Icon(icon, color: c.textSecondary, size: 21),
      suffixIcon: suffix,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c.divider, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c.primary, width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c.danger, width: 1.6),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c.danger, width: 1.8),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
    );
  }

  Widget _buildEmailField(AppColors c) {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.right,
      style: TextStyle(fontSize: 14, color: c.textPrimary),
      decoration: _fieldDecoration(
        c,
        hint: 'user@school.edu',
        icon: Icons.mail_outline_rounded,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'الرجاء إدخال البريد الإلكتروني';
        }
        if (!value.contains('@') || !value.contains('.')) {
          return 'الرجاء إدخال بريد إلكتروني صحيح';
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField(AppColors c) {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.right,
      style: TextStyle(fontSize: 14, color: c.textPrimary),
      decoration: _fieldDecoration(
        c,
        hint: '••••••••',
        icon: Icons.lock_outline_rounded,
        suffix: IconButton(
          icon: Icon(
            _obscurePassword
                ? Icons.visibility_off_rounded
                : Icons.visibility_rounded,
            color: c.textSecondary,
            size: 20,
          ),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        ),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'الرجاء إدخال كلمة المرور';
        }
        if (value.length < 6) {
          return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
        }
        return null;
      },
    );
  }

  Widget _buildLoginButton(AppColors c) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: FilledButton(
        onPressed: _isLoading ? null : _login,
        style: FilledButton.styleFrom(
          backgroundColor: c.primary,
          foregroundColor: c.onPrimary,
          disabledBackgroundColor: c.primary.withValues(alpha: 0.6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: _isLoading
              ? const SizedBox(
                  key: ValueKey('loading'),
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.4,
                  ),
                )
              : const Row(
                  key: ValueKey('label'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'تسجيل الدخول',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 20,
                      color: Colors.white,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildRegisterLink(AppColors c) {
    return GlassSurface(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
      borderRadius: BorderRadius.circular(20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'ليس لديك حساب؟',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              height: 1.5,
              color: c.textSecondary,
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: () => context.pushReplacement('/register'),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Text(
                'إنشاء حساب جديد',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  height: 1.5,
                  color: c.primary,
                  decoration: TextDecoration.underline,
                  decorationColor: c.primary.withValues(alpha: 0.3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DevAccount {
  final String label;
  final String email;
  final String password;
  final String role;
  final IconData icon;
  final Color color;

  const _DevAccount({
    required this.label,
    required this.email,
    required this.password,
    required this.role,
    required this.icon,
    required this.color,
  });
}

class _DevAccountButton extends StatelessWidget {
  final _DevAccount account;
  final VoidCallback onTap;

  const _DevAccountButton({required this.account, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: account.color.withValues(alpha: 0.3), width: 1.2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(account.icon, size: 16, color: account.color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  account.label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: account.color,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
