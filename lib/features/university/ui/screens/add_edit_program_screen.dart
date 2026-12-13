import 'package:flutter/material.dart';

import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_form.dart';
import 'package:nextstep_ai_app/core/widgets/app_page_header.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';

class AddEditProgramScreen extends StatefulWidget {
  final Map<String, dynamic>? programData;
  final bool isEditing;

  const AddEditProgramScreen({
    super.key,
    this.programData,
    this.isEditing = false,
  });

  @override
  State<AddEditProgramScreen> createState() => _AddEditProgramScreenState();
}

class _AddEditProgramScreenState extends State<AddEditProgramScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _minScoreController = TextEditingController();
  final _feeController = TextEditingController();
  final _creditHoursController = TextEditingController();

  String? _selectedFaculty;
  String? _selectedType;
  bool _isActive = true;

  final List<Map<String, dynamic>> _faculties = <Map<String, dynamic>>[
    <String, dynamic>{'id': 1, 'name': 'كلية الهندسة وتكنولوجيا المعلومات'},
    <String, dynamic>{'id': 2, 'name': 'كلية العلوم الإدارية والمالية'},
    <String, dynamic>{'id': 3, 'name': 'كلية الآداب والعلوم الإنسانية'},
    <String, dynamic>{'id': 4, 'name': 'كلية العلوم الصحية'},
  ];

  final List<String> _programTypes = <String>[
    'بكالوريوس',
    'ماجستير',
    'دكتوراه',
    'دبلوم',
  ];

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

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

    if (widget.isEditing && widget.programData != null) {
      final data = widget.programData!;
      _nameController.text = data['name'] ?? '';
      _descriptionController.text = data['description'] ?? '';
      _minScoreController.text = data['minScore']?.toString() ?? '';
      _feeController.text = data['fee']?.toString() ?? '';
      _creditHoursController.text = data['creditHours']?.toString() ?? '';
      _selectedFaculty = (data['faculty'] ?? data['facultyName'])?.toString();
      _selectedType = data['type'];
      _isActive = data['isActive'] ?? true;
    }

    _animationController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _minScoreController.dispose();
    _feeController.dispose();
    _creditHoursController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _saveProgram() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;

    final Map<String, dynamic> updated = <String, dynamic>{
      'id': widget.programData?['id'],
      'name': _nameController.text.trim(),
      'faculty': _selectedFaculty,
      'type': _selectedType,
      'description': _descriptionController.text.trim(),
      'minScore': double.tryParse(_minScoreController.text.trim()),
      'fee': double.tryParse(_feeController.text.trim()),
      'creditHours': int.tryParse(_creditHoursController.text.trim()),
      'isActive': _isActive,
    };
    setState(() => _isLoading = false);
    Navigator.pop(context, updated);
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
            slivers: <Widget>[
            AppSliverPageHeader(
              title: widget.isEditing ? 'تعديل تخصص' : 'إضافة تخصص جديد',
              subtitle: widget.isEditing
                  ? 'قم بتحديث معلومات التخصص'
                  : 'أضف تخصصاً جديداً للجامعة',
              expandedHeight: 140,
            ),
            SliverToBoxAdapter(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SlideTransition(
                  position: _slideAnimation,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppLayout.maxFormWidth,
                      ),
                      child: Padding(
                        padding: context.pagePadding.copyWith(
                          top: AppSpacing.lg,
                          bottom: AppSpacing.xxl,
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              AppNoticeCard(
                                title: 'حفظ محلي',
                                message:
                                    'يتم حفظ التعديلات على هذا الجهاز فقط، ولا تُرسل إلى الخادم.',
                                icon: Icons.cloud_off_rounded,
                                tone: AppNoticeTone.info,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppFormSection(
                                title: 'المعلومات الأساسية',
                                subtitle: 'اسم التخصص والكلية والنوع',
                                icon: Icons.school_rounded,
                                children: <Widget>[
                                  AppTextField(
                                    controller: _nameController,
                                    label: 'اسم التخصص',
                                    hint: 'أدخل اسم التخصص',
                                    icon: Icons.school_rounded,
                                    validator: (String? value) {
                                      if (value == null || value.isEmpty) {
                                        return 'الرجاء إدخال اسم التخصص';
                                      }
                                      return null;
                                    },
                                  ),
                                  AppDropdownField<String>(
                                    label: 'الكلية',
                                    value: _selectedFaculty,
                                    hint: 'اختر الكلية',
                                    icon: Icons.business_rounded,
                                    items: _faculties
                                        .map(
                                          (Map<String, dynamic> f) =>
                                              DropdownMenuItem<String>(
                                            value: f['name'] as String,
                                            child: Text(f['name'] as String),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (String? value) {
                                      setState(() => _selectedFaculty = value);
                                    },
                                    validator: (String? value) {
                                      if (value == null || value.isEmpty) {
                                        return 'الرجاء اختيار الكلية';
                                      }
                                      return null;
                                    },
                                  ),
                                  AppDropdownField<String>(
                                    label: 'نوع التخصص',
                                    value: _selectedType,
                                    hint: 'اختر النوع',
                                    icon: Icons.category_rounded,
                                    items: _programTypes
                                        .map(
                                          (String item) =>
                                              DropdownMenuItem<String>(
                                            value: item,
                                            child: Text(item),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (String? value) {
                                      setState(() => _selectedType = value);
                                    },
                                    validator: (String? value) {
                                      if (value == null || value.isEmpty) {
                                        return 'الرجاء اختيار نوع التخصص';
                                      }
                                      return null;
                                    },
                                  ),
                                  AppTextField(
                                    controller: _descriptionController,
                                    label: 'الوصف',
                                    hint: 'وصف التخصص...',
                                    icon: Icons.description_rounded,
                                    maxLines: 3,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppFormSection(
                                title: 'المعلومات الأكاديمية',
                                subtitle: 'الحد الأدنى والرسوم والساعات',
                                icon: Icons.grade_rounded,
                                children: <Widget>[
                                  AppTextField(
                                    controller: _minScoreController,
                                    label: 'الحد الأدنى (%)',
                                    hint: '85.0',
                                    icon: Icons.trending_up_rounded,
                                    keyboardType: TextInputType.number,
                                    validator: (String? value) {
                                      if (value == null || value.isEmpty) {
                                        return 'الرجاء إدخال الحد الأدنى';
                                      }
                                      final double? score =
                                          double.tryParse(value);
                                      if (score == null ||
                                          score < 50 ||
                                          score > 100) {
                                        return 'الحد الأدنى بين 50 و 100';
                                      }
                                      return null;
                                    },
                                  ),
                                  AppTextField(
                                    controller: _feeController,
                                    label: 'رسوم الساعة (₪)',
                                    hint: '120.0',
                                    icon: Icons.payments_outlined,
                                    keyboardType: TextInputType.number,
                                    validator: (String? value) {
                                      if (value == null || value.isEmpty) {
                                        return 'الرجاء إدخال رسوم الساعة';
                                      }
                                      final double? fee =
                                          double.tryParse(value);
                                      if (fee == null || fee < 0) {
                                        return 'الرجاء إدخال قيمة صحيحة';
                                      }
                                      return null;
                                    },
                                  ),
                                  AppTextField(
                                    controller: _creditHoursController,
                                    label: 'إجمالي الساعات',
                                    hint: '132',
                                    icon: Icons.timer_rounded,
                                    keyboardType: TextInputType.number,
                                    validator: (String? value) {
                                      if (value == null || value.isEmpty) {
                                        return 'الرجاء إدخال إجمالي الساعات';
                                      }
                                      final int? hours = int.tryParse(value);
                                      if (hours == null || hours < 0) {
                                        return 'الرجاء إدخال قيمة صحيحة';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppFormSection(
                                title: 'معلومات إضافية',
                                subtitle: 'حالة ظهور التخصص',
                                icon: Icons.settings_rounded,
                                children: <Widget>[
                                  AppSwitchTile(
                                    title: 'التخصص نشط',
                                    subtitle: 'عرض التخصص للطلاب',
                                    icon: Icons.toggle_on_outlined,
                                    value: _isActive,
                                    onChanged: (bool value) {
                                      setState(() => _isActive = value);
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xl),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: c.glassFill,
              border: Border(top: BorderSide(color: c.glassBorder)),
            ),
            child: AppPrimaryButton(
              label: widget.isEditing ? 'حفظ التغييرات' : 'إضافة التخصص',
              icon: widget.isEditing ? Icons.save_rounded : Icons.add_rounded,
              loading: _isLoading,
              onPressed: _saveProgram,
            ),
          ),
        ),
      ),
    );
  }
}
