import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_states.dart';
import 'package:nextstep_ai_app/core/widgets/glass_surface.dart';
import 'package:nextstep_ai_app/features/student/ui/widgets/student_home_shared.dart';

/// Variant B (Glass): deep navy header area with one real frosted-glass hero
/// card over it, clean white content sheet below, and glass bottom navigation.
class StudentHomeGlassScreen extends StatefulWidget {
  const StudentHomeGlassScreen({super.key});

  @override
  State<StudentHomeGlassScreen> createState() => _StudentHomeGlassScreenState();
}

class _StudentHomeGlassScreenState extends State<StudentHomeGlassScreen> {
  static const Color _deepNavyTop = Color(0xFF102255);
  static const Color _inputSurface = Color(0xFFF7F8FA);
  static const Color _hairlineDivider = Color(0xFFE2E8F0);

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
    final Color sheetBg = c.isDark ? c.background : c.surface;
    final Color inputBg = c.isDark ? c.surfaceAlt : _inputSurface;
    final Color divider = c.isDark ? c.divider : _hairlineDivider;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: sheetBg,
        body: _isLoading
            ? _buildLoading(c)
            : _errorMessage != null
                ? SafeArea(
                    child: AppErrorState(
                      message: _errorMessage!,
                      onRetry: _loadData,
                    ),
                  )
                : _buildBody(c, sheetBg, inputBg, divider),
      ),
    );
  }

  Widget _buildLoading(AppColors c) {
    return ColoredBox(
      color: c.primary,
      child: const SafeArea(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }

  Widget _buildBody(
    AppColors c,
    Color sheetBg,
    Color inputBg,
    Color divider,
  ) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _buildNavyGlassHeader(c, sheetBg),
          ColoredBox(
            color: sheetBg,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                StudentHomeSpace.s16,
                0,
                StudentHomeSpace.s16,
                studentHomeBottomClearance(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  StudentHomeAskInputRow(
                    backgroundColor: inputBg,
                    borderColor: divider,
                    onTap: () => context.push('/chat'),
                  ),
                  const SizedBox(height: StudentHomeSpace.s32),
                  StudentHomeRecommendationsSection(
                    assessmentCompleted: _data.assessmentCompleted,
                    boxed: false,
                    borderColor: divider,
                    onViewAll: () => studentHomeSwitchTab(2),
                  ),
                  const SizedBox(height: StudentHomeSpace.s32),
                  StudentHomeServicesSection(
                    boxed: false,
                    borderColor: divider,
                    onAssessment: () => studentHomeSwitchTab(1),
                    onRecommendations: () => studentHomeSwitchTab(2),
                    onAdvisor: () => context.push('/chat'),
                    onProfile: () => studentHomeSwitchTab(3),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavyGlassHeader(AppColors c, Color sheetBg) {
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: RepaintBoundary(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: <Color>[_deepNavyTop, c.primary],
                ),
              ),
              child: Stack(
                children: <Widget>[
                  PositionedDirectional(
                    top: 64,
                    end: -48,
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: <Color>[
                            c.accent.withValues(alpha: 0.42),
                            c.accent.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    bottom: 24,
                    start: -32,
                    child: Container(
                      width: 190,
                      height: 190,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: <Color>[
                            c.onPrimary.withValues(alpha: 0.16),
                            c.onPrimary.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  StudentHomeSpace.s16,
                  StudentHomeSpace.s16,
                  StudentHomeSpace.s16,
                  StudentHomeSpace.s24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    StudentHomeHeader(
                      firstName: _data.firstName,
                      foregroundColor: c.onPrimary,
                      onNotifications: () =>
                          context.push('/student/notifications'),
                      onMenu: () => Scaffold.of(context).openDrawer(),
                    ),
                    const SizedBox(height: StudentHomeSpace.s24),
                    GlassSurface(
                      borderRadius: BorderRadius.circular(16),
                      padding: const EdgeInsetsDirectional.all(
                        StudentHomeSpace.s24,
                      ),
                      color: c.onPrimary.withValues(alpha: 0.14),
                      borderColor: c.onPrimary.withValues(alpha: 0.28),
                      showShadow: false,
                      child: StudentHomeAssessmentHeroContent(
                        data: _data,
                        onPrimaryAction: () => studentHomeSwitchTab(1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              height: 24,
              decoration: BoxDecoration(
                color: sheetBg,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
