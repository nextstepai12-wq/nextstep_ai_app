import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_dialogs.dart';
import 'package:nextstep_ai_app/core/widgets/app_form.dart';
import 'package:nextstep_ai_app/core/widgets/app_page_header.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';
import 'package:nextstep_ai_app/core/widgets/app_search_field.dart';
import 'package:nextstep_ai_app/core/widgets/app_snack.dart';
import 'package:nextstep_ai_app/core/widgets/app_states.dart';

class ManageFacultiesScreen extends StatefulWidget {
  const ManageFacultiesScreen({super.key});

  @override
  State<ManageFacultiesScreen> createState() => _ManageFacultiesScreenState();
}

class _ManageFacultiesScreenState extends State<ManageFacultiesScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isLoading = true;
  String _searchQuery = '';

  final List<Map<String, dynamic>> _faculties = <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 1,
      'name': 'كلية الهندسة وتكنولوجيا المعلومات',
      'type': 'كلية',
      'programs_count': 8,
      'students_count': 850,
      'dean': 'د. أحمد الخطيب',
      'email': 'engineering@university.edu',
      'description': 'تقدم برامج متميزة في مجالات الهندسة وتكنولوجيا المعلومات',
    },
    <String, dynamic>{
      'id': 2,
      'name': 'كلية العلوم الإدارية والمالية',
      'type': 'كلية',
      'programs_count': 5,
      'students_count': 620,
      'dean': 'د. سارة الجمل',
      'email': 'business@university.edu',
      'description': 'تقدم برامج في الإدارة والمالية والمحاسبة',
    },
    <String, dynamic>{
      'id': 3,
      'name': 'كلية الآداب والعلوم الإنسانية',
      'type': 'كلية',
      'programs_count': 6,
      'students_count': 480,
      'dean': 'د. محمد السيد',
      'email': 'arts@university.edu',
      'description': 'تقدم برامج في اللغات والتاريخ والفلسفة',
    },
    <String, dynamic>{
      'id': 4,
      'name': 'كلية العلوم الصحية',
      'type': 'كلية',
      'programs_count': 4,
      'students_count': 390,
      'dean': 'د. نادية عزمي',
      'email': 'health@university.edu',
      'description': 'تقدم برامج في التمريض والصحة العامة',
    },
    <String, dynamic>{
      'id': 5,
      'name': 'عمادة البحث العلمي',
      'type': 'عمادة',
      'programs_count': 0,
      'students_count': 0,
      'dean': 'د. خالد يونس',
      'email': 'research@university.edu',
      'description': 'تهتم بدعم البحث العلمي وتشجيع الابتكار',
    },
  ];

  List<Map<String, dynamic>> get _filteredFaculties {
    if (_searchQuery.isEmpty) return _faculties;
    return _faculties
        .where(
          (f) =>
              f['name'].contains(_searchQuery) ||
              f['type'].contains(_searchQuery) ||
              f['dean'].contains(_searchQuery),
        )
        .toList();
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

    Future<void>.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _animationController.forward();
        });
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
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
              AppPageHeader(
              title: 'الكليات والأقسام',
              subtitle: '${_faculties.length} كلية ووحدة أكاديمية',
              onBack: () => Navigator.pop(context),
              actions: <Widget>[
                AppIconAction(
                  icon: Icons.add_rounded,
                  tooltip: 'إضافة كلية',
                  onPressed: _showAddFacultyDialog,
                  background: Colors.white.withValues(alpha: 0.16),
                  foreground: c.onPrimary,
                ),
              ],
            ),
            Expanded(
              child: _isLoading
                  ? const AppLoadingState(message: 'جاري تحميل الكليات...')
                  : FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: _slideAnimation,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppLayout.maxContentWidth,
                            ),
                            child: Column(
                              children: <Widget>[
                                _buildSearchBar(c),
                                _buildStatsRow(c),
                                Expanded(
                                  child: _filteredFaculties.isEmpty
                                      ? AppEmptyState(
                                          icon: Icons.business_outlined,
                                          title: _searchQuery.isEmpty
                                              ? 'لا توجد كليات'
                                              : 'لا توجد نتائج مطابقة',
                                          message: _searchQuery.isEmpty
                                              ? 'أضف كلية جديدة باستخدام زر الإضافة'
                                              : 'جرب تغيير كلمات البحث',
                                          actionLabel: _searchQuery.isEmpty
                                              ? 'إضافة كلية'
                                              : null,
                                          onAction: _searchQuery.isEmpty
                                              ? _showAddFacultyDialog
                                              : null,
                                        )
                                      : ListView.builder(
                                          physics:
                                              const BouncingScrollPhysics(),
                                          padding: const EdgeInsetsDirectional
                                              .fromSTEB(
                                            AppSpacing.md,
                                            AppSpacing.xs,
                                            AppSpacing.md,
                                            AppSpacing.xl,
                                          ),
                                          itemCount: _filteredFaculties.length,
                                          itemBuilder: (context, index) {
                                            final faculty =
                                                _filteredFaculties[index];
                                            return _buildFacultyCard(
                                              c,
                                              faculty,
                                            );
                                          },
                                        ),
                                ),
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
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _showAddFacultyDialog,
          icon: Icon(Icons.add_rounded, color: c.onPrimary),
          label: Text(
            'إضافة كلية',
            style: context.textStyles.labelLarge?.copyWith(
              color: c.onPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(AppColors c) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: AppSearchField(
        hint: 'بحث عن كلية...',
        semanticLabel: 'بحث عن كلية',
        onChanged: (String value) {
          setState(() {
            _searchQuery = value;
          });
        },
      ),
    );
  }

  Widget _buildStatsRow(AppColors c) {
    final int totalStudents = _faculties.fold<int>(
      0,
      (sum, f) => sum + (f['students_count'] as int),
    );
    final int totalPrograms = _faculties.fold<int>(
      0,
      (sum, f) => sum + (f['programs_count'] as int),
    );

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: AppCard(
        padding: const EdgeInsets.symmetric(
          vertical: AppSpacing.sm,
          horizontal: AppSpacing.xs,
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: _buildStatItem(
                c,
                label: 'الكليات',
                value: _faculties.length.toString(),
                icon: Icons.business_rounded,
                color: c.info,
              ),
            ),
            Container(width: 1, height: 40, color: c.divider),
            Expanded(
              child: _buildStatItem(
                c,
                label: 'التخصصات',
                value: totalPrograms.toString(),
                icon: Icons.school_rounded,
                color: c.success,
              ),
            ),
            Container(width: 1, height: 40, color: c.divider),
            Expanded(
              child: _buildStatItem(
                c,
                label: 'الطلاب',
                value: totalStudents.toString(),
                icon: Icons.people_rounded,
                color: c.warning,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(
    AppColors c, {
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: <Widget>[
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              value,
              style: context.textStyles.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: c.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: context.textStyles.labelSmall?.copyWith(
            color: c.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildFacultyCard(AppColors c, Map<String, dynamic> faculty) {
    final bool isDeanship = faculty['type'] == 'عمادة';
    final Color accentColor = isDeanship ? c.purple : c.info;
    final Color accentSoft = isDeanship ? c.purpleSoft : c.infoSoft;

    return AppCard(
      margin: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: accentSoft,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(
                  isDeanship
                      ? Icons.emoji_objects_rounded
                      : Icons.account_balance_rounded,
                  color: accentColor,
                  size: 22,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      faculty['name'] as String,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.textStyles.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: <Widget>[
                        AppBadge(
                          label: faculty['type'] as String,
                          tone: isDeanship
                              ? AppBadgeTone.purple
                              : AppBadgeTone.brand,
                          dense: true,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            faculty['dean'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textStyles.labelSmall?.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AppIconAction(
                icon: Icons.more_vert_rounded,
                tooltip: 'خيارات الكلية',
                onPressed: () => _showFacultyOptions(faculty),
                background: c.surfaceAlt,
                size: 44,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              AppBadge(
                icon: Icons.school_rounded,
                label: '${faculty['programs_count']} تخصص',
                tone: AppBadgeTone.info,
                dense: true,
              ),
              AppBadge(
                icon: Icons.people_rounded,
                label: '${faculty['students_count']} طالب',
                tone: AppBadgeTone.success,
                dense: true,
              ),
              AppBadge(
                icon: Icons.email_rounded,
                label: faculty['email'] as String,
                tone: AppBadgeTone.warning,
                dense: true,
              ),
            ],
          ),
          if ((faculty['description'] as String?)?.isNotEmpty ?? false) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              faculty['description'] as String,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.textStyles.bodySmall?.copyWith(
                color: c.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showAddFacultyDialog() {
    final _formKey = GlobalKey<FormState>();
    final _nameController = TextEditingController();
    final _deanController = TextEditingController();
    final _emailController = TextEditingController();
    final _descriptionController = TextEditingController();
    String _selectedType = 'كلية';

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('إضافة كلية جديدة'),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AppTextField(
                  controller: _nameController,
                  label: 'اسم الكلية',
                  hint: 'أدخل اسم الكلية',
                  icon: Icons.account_balance_rounded,
                  validator: (String? value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء إدخال اسم الكلية';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                AppDropdownField<String>(
                  label: 'النوع',
                  value: _selectedType,
                  icon: Icons.category_rounded,
                  items: const <DropdownMenuItem<String>>[
                    DropdownMenuItem<String>(
                      value: 'كلية',
                      child: Text('كلية'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'عمادة',
                      child: Text('عمادة'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'معهد',
                      child: Text('معهد'),
                    ),
                  ],
                  onChanged: (String? value) {
                    if (value != null) {
                      _selectedType = value;
                    }
                  },
                  validator: (String? value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء اختيار النوع';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  controller: _deanController,
                  label: 'اسم العميد',
                  hint: 'أدخل اسم العميد',
                  icon: Icons.person_rounded,
                  validator: (String? value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء إدخال اسم العميد';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  controller: _emailController,
                  label: 'البريد الإلكتروني',
                  hint: 'faculty@university.edu',
                  icon: Icons.email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  ltr: true,
                  validator: (String? value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء إدخال البريد الإلكتروني';
                    }
                    if (!value.contains('@')) {
                      return 'بريد إلكتروني غير صحيح';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  controller: _descriptionController,
                  label: 'الوصف',
                  hint: 'وصف الكلية...',
                  icon: Icons.description_rounded,
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ),
        actions: <Widget>[
          AppSecondaryButton(
            label: 'إلغاء',
            compact: true,
            fullWidth: false,
            onPressed: () => Navigator.pop(dialogContext),
          ),
          AppPrimaryButton(
            label: 'إضافة',
            compact: true,
            fullWidth: false,
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                final nextId = _faculties.isEmpty
                    ? 1
                    : _faculties
                            .map((f) => f['id'] as int)
                            .reduce((a, b) => a > b ? a : b) +
                        1;
                setState(() {
                  _faculties.add(<String, dynamic>{
                    'id': nextId,
                    'name': _nameController.text.trim(),
                    'type': _selectedType,
                    'programs_count': 0,
                    'students_count': 0,
                    'dean': _deanController.text.trim(),
                    'email': _emailController.text.trim(),
                    'description': _descriptionController.text.trim(),
                  });
                });
                Navigator.pop(dialogContext);
                _showSnackBar('تمت إضافة الكلية محلياً');
              }
            },
          ),
        ],
      ),
    );
  }

  void _showFacultyOptions(Map<String, dynamic> faculty) {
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
                  icon: Icons.edit_rounded,
                  title: 'تعديل',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showEditFacultyDialog(faculty);
                  },
                ),
                AppSheetOption(
                  icon: Icons.school_rounded,
                  title: 'عرض التخصصات',
                  color: c.info,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push('/university/programs');
                  },
                ),
                AppSheetOption(
                  icon: Icons.people_rounded,
                  title: 'عرض الطلاب',
                  color: c.success,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    context.push('/university/students');
                  },
                ),
                AppSheetOption(
                  icon: Icons.delete_rounded,
                  title: 'حذف',
                  destructive: true,
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showDeleteDialog(faculty);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditFacultyDialog(Map<String, dynamic> faculty) {
    final _formKey = GlobalKey<FormState>();
    final _nameController = TextEditingController(
      text: faculty['name'] as String?,
    );
    final _deanController = TextEditingController(
      text: faculty['dean'] as String?,
    );
    final _emailController = TextEditingController(
      text: faculty['email'] as String?,
    );
    final _descriptionController = TextEditingController(
      text: faculty['description'] as String? ?? '',
    );
    String _selectedType = faculty['type'] as String;

    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('تعديل الكلية'),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AppTextField(
                  controller: _nameController,
                  label: 'اسم الكلية',
                  icon: Icons.account_balance_rounded,
                  validator: (String? value) {
                    if (value == null || value.isEmpty) {
                      return 'الرجاء إدخال اسم الكلية';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                AppDropdownField<String>(
                  label: 'النوع',
                  value: _selectedType,
                  icon: Icons.category_rounded,
                  items: const <DropdownMenuItem<String>>[
                    DropdownMenuItem<String>(
                      value: 'كلية',
                      child: Text('كلية'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'عمادة',
                      child: Text('عمادة'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'معهد',
                      child: Text('معهد'),
                    ),
                  ],
                  onChanged: (String? value) {
                    if (value != null) {
                      _selectedType = value;
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  controller: _deanController,
                  label: 'اسم العميد',
                  icon: Icons.person_rounded,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  controller: _emailController,
                  label: 'البريد الإلكتروني',
                  icon: Icons.email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  ltr: true,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  controller: _descriptionController,
                  label: 'الوصف',
                  hint: 'وصف الكلية...',
                  icon: Icons.description_rounded,
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ),
        actions: <Widget>[
          AppSecondaryButton(
            label: 'إلغاء',
            compact: true,
            fullWidth: false,
            onPressed: () => Navigator.pop(dialogContext),
          ),
          AppPrimaryButton(
            label: 'حفظ التغييرات',
            compact: true,
            fullWidth: false,
            onPressed: () {
              if (_formKey.currentState!.validate()) {
                setState(() {
                  final index = _faculties.indexWhere(
                    (item) => item['id'] == faculty['id'],
                  );
                  if (index != -1) {
                    _faculties[index] = <String, dynamic>{
                      ..._faculties[index],
                      'name': _nameController.text.trim(),
                      'type': _selectedType,
                      'dean': _deanController.text.trim(),
                      'email': _emailController.text.trim(),
                      'description': _descriptionController.text.trim(),
                    };
                  }
                });
                Navigator.pop(dialogContext);
                _showSnackBar('تم تعديل الكلية محلياً');
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showDeleteDialog(Map<String, dynamic> faculty) async {
    final bool confirmed = await showAppConfirmDialog(
      context,
      title: 'حذف ${faculty['name']}',
      message: 'هل أنت متأكد من رغبتك في حذف ${faculty['name']}؟',
      confirmLabel: 'حذف',
      destructive: true,
      icon: Icons.delete_outline_rounded,
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _faculties.removeWhere((item) => item['id'] == faculty['id']);
    });
    _showSnackBar('تم حذف الكلية محلياً');
  }

  void _showSnackBar(String message) {
    AppSnack.success(context, message);
  }
}
