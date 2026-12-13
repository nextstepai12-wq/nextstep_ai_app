import 'package:flutter/material.dart';

import 'package:nextstep_ai_app/core/helpers/hive_storage.dart';
import 'package:nextstep_ai_app/core/networking/supabase_service.dart';
import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_form.dart';
import 'package:nextstep_ai_app/core/widgets/app_page_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_responsive.dart';
import 'package:nextstep_ai_app/core/widgets/app_snack.dart';
import 'package:nextstep_ai_app/core/widgets/app_states.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';
import 'package:nextstep_ai_app/features/admin/data/models/program_model.dart';
import 'package:nextstep_ai_app/features/admin/data/repos/program_repository.dart';

class AdminAddProgramScreen extends StatefulWidget {
  final bool isEditing;
  final ProgramModel? programData;

  const AdminAddProgramScreen({
    super.key,
    this.isEditing = false,
    this.programData,
  });

  @override
  State<AdminAddProgramScreen> createState() => _AdminAddProgramScreenState();
}

class _AdminAddProgramScreenState extends State<AdminAddProgramScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _durationController = TextEditingController();

  String? _selectedUniversityId;
  String _selectedType = 'بكالوريوس';
  bool _isLoading = true;
  bool _isSubmitting = false;
  bool _isActive = true;
  String? _errorMessage;

  List<Map<String, dynamic>> _universities = <Map<String, dynamic>>[];

  final Map<String, double> _dimensions = <String, double>{
    'programming': 50,
    'math': 50,
    'communication': 50,
    'research': 50,
    'practical': 50,
    'management': 50,
  };

  static const List<String> _types = <String>[
    'بكالوريوس',
    'ماجستير',
    'دكتوراه',
    'دبلوم',
  ];

  @override
  void initState() {
    super.initState();
    _loadUniversities();
    if (widget.isEditing && widget.programData != null) {
      _populateFields(widget.programData!);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _loadUniversities() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      try {
        final dynamic cached =
            await HiveStorage.getData('universities_cache', 'universities');
        if (cached is List && cached.isNotEmpty) {
          if (!mounted) return;
          setState(() {
            _universities = List<Map<String, dynamic>>.from(cached);
            _isLoading = false;
          });
          return;
        }
      } catch (_) {}

      final dynamic response = await SupabaseService()
          .client
          .from('universities')
          .select('id, name, status')
          .eq('status', 'active');

      if (response is List && response.isNotEmpty) {
        final List<Map<String, dynamic>> data =
            List<Map<String, dynamic>>.from(response);
        try {
          await HiveStorage.saveData(
            'universities_cache',
            'universities',
            data,
          );
        } catch (_) {}
        if (!mounted) return;
        setState(() {
          _universities = data;
          _isLoading = false;
        });
      } else {
        if (!mounted) return;
        setState(() {
          _universities = <Map<String, dynamic>>[];
          _errorMessage = 'لا توجد جامعات متاحة. أضف جامعة أولاً.';
          _isLoading = false;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _universities = <Map<String, dynamic>>[];
        _errorMessage = 'تعذّر تحميل الجامعات. حاول مرة أخرى.';
        _isLoading = false;
      });
    }
  }

  void _populateFields(ProgramModel program) {
    _nameController.text = program.name;
    _descriptionController.text = program.description;
    _durationController.text = program.duration.toString();
    _selectedUniversityId = program.universityId;
    _selectedType = _types.contains(program.type) ? program.type : _types.first;
    _isActive = program.isActive;

    final Map<String, double>? dimensions = program.dimensions;
    if (dimensions != null) {
      for (final String key in _dimensions.keys) {
        _dimensions[key] = dimensions[key] ?? 50;
      }
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedUniversityId == null) {
      AppSnack.warning(context, 'الرجاء اختيار الجامعة');
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final ProgramModel program = ProgramModel(
        id: widget.isEditing
            ? widget.programData!.id
            : DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        type: _selectedType,
        duration: int.parse(_durationController.text.trim()),
        universityId: _selectedUniversityId!,
        isActive: _isActive,
        dimensions: _dimensions,
        createdAt:
            widget.isEditing ? widget.programData!.createdAt : DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final ProgramRepository repository = ProgramRepository();
      if (widget.isEditing) {
        await repository.updateProgram(program);
      } else {
        await repository.createProgram(program);
      }

      if (!mounted) return;
      AppSnack.success(
        context,
        widget.isEditing ? 'تم تحديث التخصص بنجاح' : 'تم إضافة التخصص بنجاح',
      );
      Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        AppSnack.error(context, 'تعذّر حفظ التخصص. حاول مرة أخرى.');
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
          child: _isLoading
              ? const AppLoadingState(message: 'جارٍ تحميل البيانات...')
              : CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: <Widget>[
                  AppSliverPageHeader(
                    title:
                        widget.isEditing ? 'تعديل التخصص' : 'إضافة تخصص جديد',
                    subtitle: 'بيانات التخصص ومعايير المطابقة',
                    expandedHeight: 140,
                  ),
                  SliverToBoxAdapter(
                    child: AppPageBody(
                      maxWidth: AppLayout.maxFormWidth,
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.lg,
                        AppSpacing.md,
                        AppSpacing.xxxl,
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            if (_errorMessage != null) ...<Widget>[
                              AppNoticeCard(
                                title: 'بيانات الجامعات',
                                message: _errorMessage!,
                                tone: AppNoticeTone.warning,
                                icon: Icons.info_outline_rounded,
                                action: TextButton(
                                  onPressed: _loadUniversities,
                                  child: const Text('إعادة المحاولة'),
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                            ],
                            _buildBasicSection(c),
                            const SizedBox(height: AppSpacing.md),
                            _buildAcademicSection(c),
                            const SizedBox(height: AppSpacing.md),
                            _buildDimensionsSection(c),
                            const SizedBox(height: AppSpacing.xl),
                            AppPrimaryButton(
                              label: widget.isEditing
                                  ? 'حفظ التعديلات'
                                  : 'إضافة التخصص',
                              icon: Icons.check_circle_outline_rounded,
                              loading: _isSubmitting,
                              onPressed: _submit,
                            ),
                          ],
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

  Widget _buildBasicSection(AppColors c) {
    return AppFormSection(
      title: 'بيانات التخصص',
      subtitle: 'الاسم والوصف والحالة',
      icon: Icons.menu_book_outlined,
      children: <Widget>[
        AppTextField(
          controller: _nameController,
          label: 'اسم التخصص',
          hint: 'مثال: علم البيانات والذكاء الاصطناعي',
          icon: Icons.school_outlined,
          textInputAction: TextInputAction.next,
          validator: (String? value) {
            if (value == null || value.trim().isEmpty) {
              return 'الرجاء إدخال اسم التخصص';
            }
            return null;
          },
        ),
        AppTextField(
          controller: _descriptionController,
          label: 'الوصف',
          hint: 'وصف مختصر عن التخصص ومجالاته',
          icon: Icons.notes_rounded,
          maxLines: 4,
          textInputAction: TextInputAction.newline,
          validator: (String? value) {
            if (value == null || value.trim().isEmpty) {
              return 'الرجاء إدخال وصف التخصص';
            }
            return null;
          },
        ),
        AppSwitchTile(
          title: 'تخصص نشط',
          subtitle: _isActive ? 'يظهر التخصص للطلاب' : 'لن يظهر التخصص للطلاب',
          icon: _isActive
              ? Icons.check_circle_outline_rounded
              : Icons.pause_circle_outline_rounded,
          value: _isActive,
          onChanged: (bool value) => setState(() => _isActive = value),
        ),
      ],
    );
  }

  Widget _buildAcademicSection(AppColors c) {
    return AppFormSection(
      title: 'التفاصيل الأكاديمية',
      subtitle: 'النوع والمدة والجامعة',
      icon: Icons.account_balance_outlined,
      children: <Widget>[
        AppDropdownField<String>(
          label: 'نوع التخصص',
          value: _selectedType,
          icon: Icons.workspace_premium_outlined,
          items: _types
              .map(
                (String type) => DropdownMenuItem<String>(
                  value: type,
                  child: Text(type),
                ),
              )
              .toList(),
          onChanged: (String? value) {
            if (value != null) setState(() => _selectedType = value);
          },
        ),
        AppTextField(
          controller: _durationController,
          label: 'المدة (بالسنوات)',
          hint: '4',
          icon: Icons.schedule_rounded,
          keyboardType: TextInputType.number,
          ltr: true,
          textInputAction: TextInputAction.done,
          validator: (String? value) {
            if (value == null || value.trim().isEmpty) {
              return 'الرجاء إدخال المدة';
            }
            final int? parsed = int.tryParse(value.trim());
            if (parsed == null || parsed <= 0) {
              return 'الرجاء إدخال رقم صحيح';
            }
            return null;
          },
        ),
        if (_universities.isEmpty)
          AppNoticeCard(
            message:
                'لا توجد جامعات متاحة لاختيارها. أضف جامعة أولاً ثم أعد المحاولة.',
            tone: AppNoticeTone.warning,
            icon: Icons.info_outline_rounded,
            action: TextButton(
              onPressed: _loadUniversities,
              child: const Text('تحديث القائمة'),
            ),
          )
        else
          AppDropdownField<String>(
            label: 'الجامعة',
            value: _selectedUniversityId,
            hint: 'اختر الجامعة',
            icon: Icons.account_balance_rounded,
            items: _universities.map((Map<String, dynamic> university) {
              final String id = (university['id'] ?? '').toString();
              final String name = (university['name'] ?? 'جامعة').toString();
              return DropdownMenuItem<String>(
                value: id,
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (university['status'] == 'pending')
                      const AppBadge(
                        label: 'قيد الانتظار',
                        tone: AppBadgeTone.warning,
                        dense: true,
                      ),
                  ],
                ),
              );
            }).toList(),
            onChanged: (String? value) =>
                setState(() => _selectedUniversityId = value),
          ),
      ],
    );
  }

  Widget _buildDimensionsSection(AppColors c) {
    return AppFormSection(
      title: 'أبعاد المطابقة',
      subtitle: 'تُستخدم لمقارنة ملف التخصص مع ملف الطالب',
      icon: Icons.tune_rounded,
      children: <Widget>[
        ..._dimensions.keys.map((String key) {
          final double value = _dimensions[key] ?? 50;
          return Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        ProgramModel.getDimensionName(key),
                        style: context.textStyles.labelMedium?.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                    Text(
                      '${value.round()}%',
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
                  max: 100,
                  divisions: 20,
                  label: '${value.round()}%',
                  onChanged: (double next) =>
                      setState(() => _dimensions[key] = next),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
