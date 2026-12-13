import 'package:flutter/material.dart';

import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_form.dart';
import 'package:nextstep_ai_app/core/widgets/app_page_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_responsive.dart';
import 'package:nextstep_ai_app/core/widgets/app_snack.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';

class AddFacultyScreen extends StatefulWidget {
  final Map<String, dynamic>? facultyData;
  final bool isEditing;

  const AddFacultyScreen({
    super.key,
    this.facultyData,
    this.isEditing = false,
  });

  @override
  State<AddFacultyScreen> createState() => _AddFacultyScreenState();
}

class _AddFacultyScreenState extends State<AddFacultyScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _isActive = true;

  final _nameController = TextEditingController();
  final _deanController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _visionController = TextEditingController();
  final _missionController = TextEditingController();

  String? _selectedType;
  String? _selectedBuilding;
  String? _selectedFloor;

  final List<String> _facultyTypes = <String>[
    'كلية',
    'عمادة',
    'معهد',
    'مركز',
  ];

  final List<String> _buildings = <String>[
    'المبنى الرئيسي',
    'المبنى الغربي',
    'المبنى الشرقي',
    'مبنى العلوم',
    'مبنى الهندسة',
  ];

  final List<String> _floors = <String>[
    'الطابق الأرضي',
    'الطابق الأول',
    'الطابق الثاني',
    'الطابق الثالث',
    'الطابق الرابع',
    'الطابق الخامس',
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

    if (widget.isEditing && widget.facultyData != null) {
      final data = widget.facultyData!;
      _nameController.text = data['name'] ?? '';
      _deanController.text = data['dean'] ?? '';
      _emailController.text = data['email'] ?? '';
      _phoneController.text = data['phone'] ?? '';
      _descriptionController.text = data['description'] ?? '';
      _visionController.text = data['vision'] ?? '';
      _missionController.text = data['mission'] ?? '';
      _selectedType = data['type'];
      _selectedBuilding = data['building'];
      _selectedFloor = data['floor'];
      _isActive = data['isActive'] ?? true;
    }

    _animationController.forward();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _deanController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _descriptionController.dispose();
    _visionController.dispose();
    _missionController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _saveFaculty() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    await Future<void>.delayed(const Duration(milliseconds: 400));

    if (!mounted) return;
    setState(() => _isLoading = false);
    AppSnack.warning(
      context,
      'نسخة تجريبية: لم يتم حفظ التغييرات في الخادم',
    );
    Navigator.pop(context, false);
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
              title: widget.isEditing ? 'تعديل الكلية' : 'إضافة كلية جديدة',
              subtitle: widget.isEditing
                  ? 'قم بتحديث معلومات الكلية'
                  : 'أضف كلية جديدة للجامعة',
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
                                title: 'وضع تجريبي',
                                message:
                                    'النموذج لا يحفظ البيانات في الخادم بعد.',
                                icon: Icons.science_outlined,
                                tone: AppNoticeTone.warning,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppFormSection(
                                title: 'المعلومات الأساسية',
                                subtitle: 'اسم الكلية ونوعها وموقعها',
                                icon: Icons.account_balance_rounded,
                                children: <Widget>[
                                  AppTextField(
                                    controller: _nameController,
                                    label: 'اسم الكلية',
                                    hint: 'أدخل اسم الكلية',
                                    icon: Icons.business_rounded,
                                    validator: (String? value) {
                                      if (value == null || value.isEmpty) {
                                        return 'الرجاء إدخال اسم الكلية';
                                      }
                                      return null;
                                    },
                                  ),
                                  AppDropdownField<String>(
                                    label: 'نوع الكلية',
                                    value: _selectedType,
                                    hint: 'اختر النوع',
                                    icon: Icons.category_rounded,
                                    items: _facultyTypes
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
                                        return 'الرجاء اختيار نوع الكلية';
                                      }
                                      return null;
                                    },
                                  ),
                                  AppAdaptiveRow(
                                    breakpoint: 520,
                                    children: <Widget>[
                                      AppDropdownField<String>(
                                        label: 'المبنى',
                                        value: _selectedBuilding,
                                        hint: 'اختر المبنى',
                                        icon: Icons.location_city_rounded,
                                        items: _buildings
                                            .map(
                                              (String item) =>
                                                  DropdownMenuItem<String>(
                                                value: item,
                                                child: Text(item),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (String? value) {
                                          setState(
                                            () => _selectedBuilding = value,
                                          );
                                        },
                                      ),
                                      AppDropdownField<String>(
                                        label: 'الطابق',
                                        value: _selectedFloor,
                                        hint: 'اختر الطابق',
                                        icon: Icons.height_rounded,
                                        items: _floors
                                            .map(
                                              (String item) =>
                                                  DropdownMenuItem<String>(
                                                value: item,
                                                child: Text(item),
                                              ),
                                            )
                                            .toList(),
                                        onChanged: (String? value) {
                                          setState(
                                            () => _selectedFloor = value,
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppFormSection(
                                title: 'معلومات الاتصال',
                                subtitle: 'بيانات العميد والتواصل',
                                icon: Icons.contact_phone_rounded,
                                children: <Widget>[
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
                                  AppTextField(
                                    controller: _emailController,
                                    label: 'البريد الإلكتروني',
                                    hint: 'dean@university.edu',
                                    icon: Icons.email_rounded,
                                    keyboardType: TextInputType.emailAddress,
                                    ltr: true,
                                    validator: (String? value) {
                                      if (value == null || value.isEmpty) {
                                        return 'الرجاء إدخال البريد الإلكتروني';
                                      }
                                      if (!value.contains('@') ||
                                          !value.contains('.')) {
                                        return 'الرجاء إدخال بريد إلكتروني صحيح';
                                      }
                                      return null;
                                    },
                                  ),
                                  AppTextField(
                                    controller: _phoneController,
                                    label: 'رقم الهاتف',
                                    hint: '+970 8 1234567',
                                    icon: Icons.phone_rounded,
                                    keyboardType: TextInputType.phone,
                                    ltr: true,
                                    validator: (String? value) {
                                      if (value == null || value.isEmpty) {
                                        return 'الرجاء إدخال رقم الهاتف';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppFormSection(
                                title: 'الرؤية والرسالة',
                                subtitle: 'توجّه الكلية وأهدافها',
                                icon: Icons.visibility_rounded,
                                children: <Widget>[
                                  AppTextField(
                                    controller: _visionController,
                                    label: 'الرؤية',
                                    hint: 'رؤية الكلية...',
                                    icon: Icons.visibility_rounded,
                                    maxLines: 2,
                                  ),
                                  AppTextField(
                                    controller: _missionController,
                                    label: 'الرسالة',
                                    hint: 'رسالة الكلية...',
                                    icon: Icons.flag_rounded,
                                    maxLines: 2,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppFormSection(
                                title: 'معلومات إضافية',
                                subtitle: 'الوصف وحالة الظهور',
                                icon: Icons.settings_rounded,
                                children: <Widget>[
                                  AppTextField(
                                    controller: _descriptionController,
                                    label: 'الوصف',
                                    hint: 'وصف الكلية...',
                                    icon: Icons.description_rounded,
                                    maxLines: 3,
                                  ),
                                  AppSwitchTile(
                                    title: 'الكلية نشطة',
                                    subtitle: 'عرض الكلية للطلاب والمستخدمين',
                                    icon: Icons.toggle_on_outlined,
                                    value: _isActive,
                                    onChanged: (bool value) {
                                      setState(() => _isActive = value);
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              AppPrimaryButton(
                                label: widget.isEditing
                                    ? 'حفظ التغييرات'
                                    : 'إضافة الكلية',
                                icon: widget.isEditing
                                    ? Icons.save_rounded
                                    : Icons.add_rounded,
                                loading: _isLoading,
                                onPressed: _saveFaculty,
                              ),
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
      ),
    );
  }
}
