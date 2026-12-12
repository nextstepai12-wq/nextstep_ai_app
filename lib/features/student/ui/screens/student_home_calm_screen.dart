import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_states.dart';
import 'package:nextstep_ai_app/features/student/ui/widgets/student_home_shared.dart';

/// Variant A (Calm): flat #F7F8FA canvas, no background blobs, white cards
/// with 1px hairline borders and no shadows, solid navy assessment hero block,
/// and glass reserved for the bottom navigation bar only.
class StudentHomeCalmScreen extends StatefulWidget {
  const StudentHomeCalmScreen({super.key});

  @override
  State<StudentHomeCalmScreen> createState() => _StudentHomeCalmScreenState();
}

class _StudentHomeCalmScreenState extends State<StudentHomeCalmScreen> {
  static const Color _calmBackground = Color(0xFFF7F8FA);
  static const Color _hairlineBorder = Color(0xFFE2E8F0);

  StudentHomeData _data = StudentHomeData.initial;
  bool _isLoading = true;
  String? _errorMessage;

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
      final StudentHomeData loaded = await StudentHomeDataLoader.load();
      if (mounted) {
        setState(() => _data = loaded);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _errorMessage = 'تعذّر تحميل البيانات');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final Color bg = c.isDark ? c.background : _calmBackground;
    final Color border = c.isDark ? c.divider : _hairlineBorder;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: bg,
        body: _isLoading
            ? _buildLoading(c, border)
            : _errorMessage != null
                ? SafeArea(
                    child: AppErrorState(
                      message: _errorMessage!,
                      onRetry: _loadData,
                    ),
                  )
                : _buildBody(c, border),
      ),
    );
  }

  Widget _buildLoading(AppColors c, Color border) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(StudentHomeSpace.s16),
        child: Column(
          children: <Widget>[
            const SizedBox(height: StudentHomeSpace.s32),
            Container(
              height: 184,
              width: double.infinity,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: border),
              ),
            ),
            const SizedBox(height: StudentHomeSpace.s16),
            Container(
              height: 52,
              width: double.infinity,
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(AppColors c, Color border) {
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        padding: EdgeInsetsDirectional.fromSTEB(
          StudentHomeSpace.s16,
          StudentHomeSpace.s16,
          StudentHomeSpace.s16,
          studentHomeBottomClearance(context),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            StudentHomeHeader(
              firstName: _data.firstName,
              foregroundColor: c.textPrimary,
              onNotifications: () => context.push('/student/notifications'),
              onMenu: () => Scaffold.of(context).openDrawer(),
            ),
            const SizedBox(height: StudentHomeSpace.s24),
            Container(
              width: double.infinity,
              padding: const EdgeInsetsDirectional.all(StudentHomeSpace.s24),
              decoration: BoxDecoration(
                color: c.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: StudentHomeAssessmentHeroContent(
                data: _data,
                onPrimaryAction: () => studentHomeSwitchTab(1),
              ),
            ),
            const SizedBox(height: StudentHomeSpace.s16),
            StudentHomeAskInputRow(
              backgroundColor: c.surface,
              borderColor: border,
              onTap: () => context.push('/chat'),
            ),
            const SizedBox(height: StudentHomeSpace.s32),
            StudentHomeRecommendationsSection(
              assessmentCompleted: _data.assessmentCompleted,
              boxed: true,
              borderColor: border,
              onViewAll: () => studentHomeSwitchTab(2),
            ),
            const SizedBox(height: StudentHomeSpace.s32),
            StudentHomeServicesSection(
              boxed: true,
              borderColor: border,
              onAssessment: () => studentHomeSwitchTab(1),
              onRecommendations: () => studentHomeSwitchTab(2),
              onAdvisor: () => context.push('/chat'),
              onProfile: () => studentHomeSwitchTab(3),
            ),
          ],
        ),
      ),
    );
  }
}
