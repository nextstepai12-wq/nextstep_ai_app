import 'package:flutter/material.dart';

import 'package:nextstep_ai_app/core/helpers/hive_storage.dart';
import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_form.dart';
import 'package:nextstep_ai_app/core/widgets/app_page_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_responsive.dart';
import 'package:nextstep_ai_app/core/widgets/app_snack.dart';
import 'package:nextstep_ai_app/core/widgets/app_states.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  int _maxLlmCallsPerUser = 50;
  int _maxTokensPerUser = 10000;
  bool _enableRag = true;
  String _selectedLlmModel = 'claude-3-sonnet-20240229';

  bool _enableAutoRecommendations = true;
  int _minCompatibilityScore = 60;

  final Map<String, double> _dimensionWeights = <String, double>{
    'programming': 1.0,
    'math': 1.0,
    'communication': 1.0,
    'research': 1.0,
    'practical': 1.0,
    'management': 1.0,
  };

  bool _requireEmailVerification = true;
  bool _enableTwoFactorAuth = false;
  bool _autoBlockSuspicious = true;

  bool _enableMaintenanceMode = false;
  String _selectedLanguage = 'ar';

  static const List<String> _llmModels = <String>[
    'claude-3-opus-20240229',
    'claude-3-sonnet-20240229',
    'claude-3-haiku-20240307',
    'gpt-4-turbo-preview',
    'gpt-3.5-turbo',
  ];

  static const List<String> _languages = <String>['ar', 'en'];

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final Map<String, dynamic> settings = await HiveStorage.getSettings();
      if (!mounted) return;

      if (settings.isNotEmpty) {
        setState(() {
          _maxLlmCallsPerUser =
              _asInt(settings['max_llm_calls_per_user']) ?? 50;
          _maxTokensPerUser = _asInt(settings['max_tokens_per_user']) ?? 10000;
          _enableRag = settings['enable_rag'] as bool? ?? true;
          _selectedLlmModel =
              (settings['llm_model'] ?? 'claude-3-sonnet-20240229').toString();
          _enableAutoRecommendations =
              settings['enable_auto_recommendations'] as bool? ?? true;
          _minCompatibilityScore =
              _asInt(settings['min_compatibility_score']) ?? 60;

          final dynamic weights = settings['dimension_weights'];
          if (weights is Map) {
            for (final String key in _dimensionWeights.keys) {
              final dynamic value = weights[key];
              if (value is num) _dimensionWeights[key] = value.toDouble();
            }
          }

          _requireEmailVerification =
              settings['require_email_verification'] as bool? ?? true;
          _enableTwoFactorAuth =
              settings['enable_two_factor_auth'] as bool? ?? false;
          _autoBlockSuspicious =
              settings['auto_block_suspicious'] as bool? ?? true;
          _enableMaintenanceMode =
              settings['enable_maintenance_mode'] as bool? ?? false;
          _selectedLanguage = (settings['language'] ?? 'ar').toString();
        });
      }

      setState(() => _isLoading = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'تعذّر تحميل الإعدادات. حاول مرة أخرى.';
        _isLoading = false;
      });
    }
  }

  int? _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  Future<void> _saveSettings() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);

    try {
      final Map<String, dynamic> settings = <String, dynamic>{
        'max_llm_calls_per_user': _maxLlmCallsPerUser,
        'max_tokens_per_user': _maxTokensPerUser,
        'enable_rag': _enableRag,
        'llm_model': _selectedLlmModel,
        'enable_auto_recommendations': _enableAutoRecommendations,
        'min_compatibility_score': _minCompatibilityScore,
        'dimension_weights': _dimensionWeights,
        'require_email_verification': _requireEmailVerification,
        'enable_two_factor_auth': _enableTwoFactorAuth,
        'auto_block_suspicious': _autoBlockSuspicious,
        'enable_maintenance_mode': _enableMaintenanceMode,
        'language': _selectedLanguage,
        'updated_at': DateTime.now().toIso8601String(),
      };

      await HiveStorage.saveSettings(settings);
      if (mounted) AppSnack.success(context, 'تم حفظ الإعدادات بنجاح');
    } catch (_) {
      if (mounted) {
        AppSnack.error(context, 'تعذّر حفظ الإعدادات. حاول مرة أخرى.');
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
              ? const AppLoadingState(message: 'جارٍ تحميل الإعدادات...')
            : _errorMessage != null
                ? AppErrorState(
                    message: _errorMessage!,
                    onRetry: _loadSettings,
                  )
                : RefreshIndicator(
                    onRefresh: _loadSettings,
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      slivers: <Widget>[
                        AppSliverPageHeader(
                          title: 'إعدادات المنصة',
                          subtitle: 'الذكاء الاصطناعي والتوصية والأمان',
                          expandedHeight: 132,
                          actions: <Widget>[
                            IconButton(
                              tooltip: 'حفظ الإعدادات',
                              onPressed: _isSaving ? null : _saveSettings,
                              icon: _isSaving
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: c.onPrimary,
                                      ),
                                    )
                                  : Icon(
                                      Icons.save_rounded,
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
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                _buildAiSettings(c),
                                const SizedBox(height: AppSpacing.md),
                                _buildRecommendationSettings(c),
                                const SizedBox(height: AppSpacing.md),
                                _buildSecuritySettings(c),
                                const SizedBox(height: AppSpacing.md),
                                _buildGeneralSettings(c),
                                const SizedBox(height: AppSpacing.xl),
                                AppPrimaryButton(
                                  label: 'حفظ الإعدادات',
                                  icon: Icons.save_rounded,
                                  loading: _isSaving,
                                  onPressed: _saveSettings,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  'تُحفظ الإعدادات محلياً على هذا الجهاز.',
                                  textAlign: TextAlign.center,
                                  style:
                                      context.textStyles.labelSmall?.copyWith(
                                    color: c.textHint,
                                  ),
                                ),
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

  Widget _buildAiSettings(AppColors c) {
    return AppFormSection(
      title: 'إعدادات الذكاء الاصطناعي',
      subtitle: 'حدود الاستخدام ونموذج اللغة',
      icon: Icons.auto_awesome_rounded,
      children: <Widget>[
        _slider(
          c,
          label: 'الحد الأقصى للمكالمات لكل مستخدم',
          value: _maxLlmCallsPerUser.toDouble(),
          min: 10,
          max: 200,
          divisions: 19,
          display: '$_maxLlmCallsPerUser مكالمة',
          onChanged: (double value) =>
              setState(() => _maxLlmCallsPerUser = value.round()),
        ),
        _slider(
          c,
          label: 'الحد الأقصى للرموز لكل مستخدم',
          value: _maxTokensPerUser.toDouble(),
          min: 1000,
          max: 50000,
          divisions: 49,
          display: '${(_maxTokensPerUser / 1000).round()}K رمز',
          onChanged: (double value) =>
              setState(() => _maxTokensPerUser = value.round()),
        ),
        AppDropdownField<String>(
          label: 'نموذج اللغة',
          value: _selectedLlmModel,
          icon: Icons.memory_rounded,
          items: _llmModels
              .map(
                (String value) => DropdownMenuItem<String>(
                  value: value,
                  child: Text(_llmLabel(value)),
                ),
              )
              .toList(),
          onChanged: (String? value) {
            if (value != null) setState(() => _selectedLlmModel = value);
          },
        ),
        AppSwitchTile(
          title: 'تفعيل تقنية RAG',
          subtitle: 'استخدام قاعدة المعرفة لتحسين دقة الإجابات',
          icon: Icons.hub_outlined,
          value: _enableRag,
          onChanged: (bool value) => setState(() => _enableRag = value),
        ),
      ],
    );
  }

  String _llmLabel(String value) {
    return switch (value) {
      'claude-3-opus-20240229' => 'Claude 3 Opus (الأقوى)',
      'claude-3-sonnet-20240229' => 'Claude 3 Sonnet (المتوازن)',
      'claude-3-haiku-20240307' => 'Claude 3 Haiku (الأسرع)',
      'gpt-4-turbo-preview' => 'GPT-4 Turbo',
      'gpt-3.5-turbo' => 'GPT-3.5 Turbo',
      _ => value,
    };
  }

  Widget _buildRecommendationSettings(AppColors c) {
    return AppFormSection(
      title: 'نظام التوصية',
      subtitle: 'حدود التوافق وأوزان الأبعاد',
      icon: Icons.recommend_outlined,
      children: <Widget>[
        _slider(
          c,
          label: 'الحد الأدنى لنسبة التوافق',
          value: _minCompatibilityScore.toDouble(),
          min: 30,
          max: 90,
          divisions: 6,
          display: '$_minCompatibilityScore%',
          onChanged: (double value) =>
              setState(() => _minCompatibilityScore = value.round()),
        ),
        AppSwitchTile(
          title: 'التوصيات التلقائية',
          subtitle: 'عرض توصيات للطلاب بعد إكمال التقييم',
          icon: Icons.auto_fix_high_rounded,
          value: _enableAutoRecommendations,
          onChanged: (bool value) =>
              setState(() => _enableAutoRecommendations = value),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'أوزان أبعاد التوصية',
          style: context.textStyles.labelLarge?.copyWith(
            color: c.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        ..._dimensionWeights.keys.map(
          (String key) => _weightSlider(c, key),
        ),
      ],
    );
  }

  Widget _weightSlider(AppColors c, String key) {
    final double value = _dimensionWeights[key] ?? 1;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  _dimensionName(key),
                  style: context.textStyles.labelMedium?.copyWith(
                    color: c.textSecondary,
                  ),
                ),
              ),
              Text(
                value.toStringAsFixed(1),
                style: context.textStyles.labelMedium?.copyWith(
                  color: c.primaryText,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          Slider(
            value: value,
            min: 0,
            max: 2,
            divisions: 20,
            label: value.toStringAsFixed(1),
            onChanged: (double next) =>
                setState(() => _dimensionWeights[key] = next),
          ),
        ],
      ),
    );
  }

  Widget _slider(
    AppColors c, {
    required String label,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String display,
    required ValueChanged<double> onChanged,
  }) {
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
              display,
              style: context.textStyles.labelMedium?.copyWith(
                color: c.primaryText,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          label: display,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildSecuritySettings(AppColors c) {
    return AppFormSection(
      title: 'الأمان',
      subtitle: 'حماية الحسابات والتحقق من الهوية',
      icon: Icons.security_rounded,
      children: <Widget>[
        AppSwitchTile(
          title: 'توثيق البريد الإلكتروني',
          subtitle: 'طلب توثيق البريد عند التسجيل',
          icon: Icons.mark_email_read_outlined,
          value: _requireEmailVerification,
          onChanged: (bool value) =>
              setState(() => _requireEmailVerification = value),
        ),
        AppSwitchTile(
          title: 'المصادقة الثنائية (2FA)',
          subtitle: 'طبقة أمان إضافية للحسابات',
          icon: Icons.verified_user_outlined,
          value: _enableTwoFactorAuth,
          onChanged: (bool value) =>
              setState(() => _enableTwoFactorAuth = value),
        ),
        AppSwitchTile(
          title: 'الحظر التلقائي للحسابات المشبوهة',
          subtitle: 'حظر الحسابات عند اكتشاف نشاط غير طبيعي',
          icon: Icons.gpp_bad_outlined,
          value: _autoBlockSuspicious,
          onChanged: (bool value) =>
              setState(() => _autoBlockSuspicious = value),
        ),
      ],
    );
  }

  Widget _buildGeneralSettings(AppColors c) {
    return AppFormSection(
      title: 'إعدادات عامة',
      subtitle: 'اللغة وحالة المنصة',
      icon: Icons.public_rounded,
      children: <Widget>[
        AppDropdownField<String>(
          label: 'اللغة الافتراضية',
          value: _selectedLanguage,
          icon: Icons.language_rounded,
          items: _languages
              .map(
                (String value) => DropdownMenuItem<String>(
                  value: value,
                  child: Text(value == 'ar' ? 'العربية' : 'English'),
                ),
              )
              .toList(),
          onChanged: (String? value) {
            if (value != null) setState(() => _selectedLanguage = value);
          },
        ),
        AppSwitchTile(
          title: 'وضع الصيانة',
          subtitle: 'تعطيل المنصة للمستخدمين مع إبقاء الإدارة',
          icon: Icons.construction_outlined,
          value: _enableMaintenanceMode,
          onChanged: (bool value) =>
              setState(() => _enableMaintenanceMode = value),
        ),
      ],
    );
  }

  String _dimensionName(String key) {
    return switch (key) {
      'programming' => 'البرمجة',
      'math' => 'الرياضيات',
      'communication' => 'التواصل',
      'research' => 'البحث العلمي',
      'practical' => 'الجانب العملي',
      'management' => 'الإدارة',
      _ => key,
    };
  }
}
