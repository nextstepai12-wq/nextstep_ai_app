import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:nextstep_ai_app/core/helpers/hive_storage.dart';
import 'package:nextstep_ai_app/core/helpers/token_manager.dart';
import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_responsive.dart';
import 'package:nextstep_ai_app/features/student/ui/screens/student_main_screen.dart';

/// Strict type scale for the redesigned student home variants: 28 / 20 / 16 / 13.
abstract final class StudentHomeType {
  static const double display = 28;
  static const double heading = 20;
  static const double body = 16;
  static const double meta = 13;
}

/// Strict spacing scale: 4 / 8 / 12 / 16 / 24 / 32.
abstract final class StudentHomeSpace {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s24 = 24;
  static const double s32 = 32;
}

class StudentHomeData {
  const StudentHomeData({
    required this.fullName,
    required this.answeredQuestions,
    required this.totalQuestions,
    required this.assessmentPercent,
    required this.assessmentCompleted,
  });

  final String fullName;
  final int answeredQuestions;
  final int totalQuestions;
  final int assessmentPercent;
  final bool assessmentCompleted;

  String get firstName {
    final String trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'طالب';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  int get remainingQuestions =>
      (totalQuestions - answeredQuestions).clamp(0, totalQuestions);

  static const StudentHomeData initial = StudentHomeData(
    fullName: 'طالب',
    answeredQuestions: 0,
    totalQuestions: 6,
    assessmentPercent: 0,
    assessmentCompleted: false,
  );
}

class StudentHomeDataLoader {
  StudentHomeDataLoader._();

  static const int totalQuestions = 6;

  static Future<StudentHomeData> load() async {
    final Map<String, String?> cachedData = await TokenManager.getUserData();
    final dynamic savedAnswers =
        await HiveStorage.getData('assessment_cache', 'answers');
    final dynamic completed =
        await HiveStorage.getData('assessment_cache', 'completed');

    final int answerCount = savedAnswers is Map ? savedAnswers.length : 0;
    final int answered = answerCount.clamp(0, totalQuestions).toInt();
    final bool isComplete = completed == true || answered >= totalQuestions;
    final int percent =
        isComplete ? 100 : ((answered / totalQuestions) * 100).round();

    return StudentHomeData(
      fullName: cachedData['name'] ?? 'طالب',
      answeredQuestions: isComplete ? totalQuestions : answered,
      totalQuestions: totalQuestions,
      assessmentPercent: percent,
      assessmentCompleted: isComplete,
    );
  }
}

class StudentMajorSample {
  const StudentMajorSample({
    required this.title,
    required this.university,
    required this.matchPercent,
    required this.duration,
    required this.description,
  });

  final String title;
  final String university;
  final int matchPercent;
  final String duration;
  final String description;

  static const List<StudentMajorSample> items = <StudentMajorSample>[
    StudentMajorSample(
      title: 'هندسة الذكاء الاصطناعي',
      university: 'جامعة الملك سعود',
      matchPercent: 98,
      duration: '4 سنوات',
      description: 'عالي الطلب في سوق العمل',
    ),
    StudentMajorSample(
      title: 'الأمن السيبراني والشبكات',
      university: 'جامعة الملك عبدالعزيز',
      matchPercent: 94,
      duration: '4 سنوات',
      description: 'مسار مستقبلي واعد',
    ),
    StudentMajorSample(
      title: 'علم البيانات وتحليل النظم',
      university: 'كلية العلوم وهندسة الحاسب',
      matchPercent: 89,
      duration: '4 سنوات',
      description: 'متزايد في قطاع الأعمال',
    ),
  ];
}

double studentHomeBottomClearance(BuildContext context) {
  final double navHeight =
      68 + StudentHomeSpace.s12 + MediaQuery.viewPaddingOf(context).bottom;
  final double insetBottom =
      math.max(MediaQuery.paddingOf(context).bottom, navHeight);
  return insetBottom + StudentHomeSpace.s32;
}

void studentHomeSwitchTab(int index) {
  StudentMainScreen.tabNotifier.value = index;
}

class StudentHomeHeader extends StatelessWidget {
  const StudentHomeHeader({
    super.key,
    required this.firstName,
    required this.foregroundColor,
    required this.onNotifications,
    required this.onMenu,
    this.unreadCount = 3,
  });

  final String firstName;
  final Color foregroundColor;
  final VoidCallback onNotifications;
  final VoidCallback onMenu;
  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            'مرحباً $firstName',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTheme.fontFamily,
              fontSize: StudentHomeType.display,
              fontWeight: FontWeight.w800,
              height: 1.2,
              color: foregroundColor,
            ),
          ),
        ),
        const SizedBox(width: StudentHomeSpace.s8),
        _HeaderActionButton(
          icon: Icons.notifications_outlined,
          tooltip: 'الإشعارات',
          color: foregroundColor,
          badgeCount: unreadCount,
          onPressed: onNotifications,
        ),
        const SizedBox(width: StudentHomeSpace.s4),
        _HeaderActionButton(
          icon: Icons.menu_rounded,
          tooltip: 'القائمة',
          color: foregroundColor,
          onPressed: onMenu,
        ),
      ],
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  const _HeaderActionButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onPressed,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onPressed;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      padding: EdgeInsets.zero,
      icon: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Icon(icon, size: 24, color: color),
          if (badgeCount > 0)
            PositionedDirectional(
              top: -6,
              end: -8,
              child: AppCountBadge(count: badgeCount, max: 9),
            ),
        ],
      ),
    );
  }
}

class StudentHomeAskInputRow extends StatelessWidget {
  const StudentHomeAskInputRow({
    super.key,
    required this.backgroundColor,
    required this.borderColor,
    required this.onTap,
  });

  final Color backgroundColor;
  final Color borderColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;

    return Semantics(
      button: true,
      label: 'اسأل NextStep AI',
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: borderColor, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: StudentHomeSpace.s16,
                vertical: StudentHomeSpace.s12,
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 20,
                    color: c.primary,
                  ),
                  const SizedBox(width: StudentHomeSpace.s12),
                  Expanded(
                    child: Text(
                      'اسأل NextStep AI عن أي تخصص',
                      maxLines: 1,
                      softWrap: false,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: StudentHomeType.body,
                        fontWeight: FontWeight.w400,
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: StudentHomeSpace.s8),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: c.textSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class StudentHomeRecommendationsSection extends StatelessWidget {
  const StudentHomeRecommendationsSection({
    super.key,
    required this.assessmentCompleted,
    required this.boxed,
    required this.borderColor,
    required this.onViewAll,
  });

  final bool assessmentCompleted;
  final bool boxed;
  final Color borderColor;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      'التوصيات المقترحة',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: StudentHomeType.heading,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                  ),
                  if (assessmentCompleted) ...<Widget>[
                    const SizedBox(width: StudentHomeSpace.s8),
                    const SampleDataBadge(),
                  ],
                ],
              ),
            ),
            if (assessmentCompleted)
              TextButton(
                onPressed: onViewAll,
                style: TextButton.styleFrom(
                  foregroundColor: c.primary,
                  minimumSize: const Size(48, 48),
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: StudentHomeSpace.s8,
                  ),
                  textStyle: const TextStyle(
                    fontFamily: AppTheme.fontFamily,
                    fontSize: StudentHomeType.meta,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('عرض الكل'),
              ),
          ],
        ),
        const SizedBox(height: StudentHomeSpace.s12),
        if (!assessmentCompleted)
          _wrapContainer(
            c: c,
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: boxed ? StudentHomeSpace.s16 : 0,
                vertical: boxed ? StudentHomeSpace.s16 : StudentHomeSpace.s4,
              ),
              child: Text(
                'تظهر توصياتك بعد إكمال التقييم',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: StudentHomeType.meta,
                  fontWeight: FontWeight.w400,
                  color: c.textSecondary,
                ),
              ),
            ),
          )
        else
          _wrapContainer(
            c: c,
            child: Column(
              children: <Widget>[
                for (int i = 0; i < StudentMajorSample.items.length; i++) ...<Widget>[
                  _RecommendationRow(
                    item: StudentMajorSample.items[i],
                    horizontalPadding: boxed ? StudentHomeSpace.s16 : 0,
                    onTap: () => context.push(
                      '/student/major-detail',
                      extra: <String, dynamic>{
                        'id': StudentMajorSample.items[i].title,
                        'name': StudentMajorSample.items[i].title,
                        'university': StudentMajorSample.items[i].university,
                        'category': 'تخصص أكاديمي',
                        'match': StudentMajorSample.items[i].matchPercent,
                        'duration': StudentMajorSample.items[i].duration,
                        'description': StudentMajorSample.items[i].description,
                      },
                    ),
                  ),
                  if (i < StudentMajorSample.items.length - 1)
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: boxed ? StudentHomeSpace.s16 : 0,
                      endIndent: boxed ? StudentHomeSpace.s16 : 0,
                      color: borderColor,
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }

  Widget _wrapContainer({required AppColors c, required Widget child}) {
    if (!boxed) return child;
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(width: double.infinity, child: child),
    );
  }
}

class _RecommendationRow extends StatelessWidget {
  const _RecommendationRow({
    required this.item,
    required this.horizontalPadding,
    required this.onTap,
  });

  final StudentMajorSample item;
  final double horizontalPadding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: horizontalPadding,
            vertical: StudentHomeSpace.s12,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: StudentHomeType.body,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: StudentHomeSpace.s4),
                    Text(
                      item.university,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: StudentHomeType.meta,
                        fontWeight: FontWeight.w400,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: StudentHomeSpace.s12),
              Text(
                '${item.matchPercent}%',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: StudentHomeType.body,
                  fontWeight: FontWeight.w700,
                  color: c.primary,
                ),
              ),
              const SizedBox(width: StudentHomeSpace.s4),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: c.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StudentHomeServicesSection extends StatelessWidget {
  const StudentHomeServicesSection({
    super.key,
    required this.boxed,
    required this.borderColor,
    required this.onAssessment,
    required this.onRecommendations,
    required this.onAdvisor,
    required this.onProfile,
  });

  final bool boxed;
  final Color borderColor;
  final VoidCallback onAssessment;
  final VoidCallback onRecommendations;
  final VoidCallback onAdvisor;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final List<({IconData icon, String title, String subtitle, VoidCallback onTap})>
        rows = <({
      IconData icon,
      String title,
      String subtitle,
      VoidCallback onTap,
    })>[
      (
        icon: Icons.psychology_outlined,
        title: 'التقييم الذكي',
        subtitle: 'تحليل الميول والقدرات',
        onTap: onAssessment,
      ),
      (
        icon: Icons.explore_outlined,
        title: 'التوصيات الأكاديمية',
        subtitle: 'التخصصات والجامعات الملائمة',
        onTap: onRecommendations,
      ),
      (
        icon: Icons.forum_outlined,
        title: 'المستشار الفوري',
        subtitle: 'إجابات مباشرة لاستفساراتك',
        onTap: onAdvisor,
      ),
      (
        icon: Icons.person_outline_rounded,
        title: 'الملف الأكاديمي',
        subtitle: 'المهارات والشهادات والنتائج',
        onTap: onProfile,
      ),
    ];

    final Widget list = Column(
      children: <Widget>[
        for (int i = 0; i < rows.length; i++) ...<Widget>[
          _ServiceRow(
            icon: rows[i].icon,
            title: rows[i].title,
            subtitle: rows[i].subtitle,
            horizontalPadding: boxed ? StudentHomeSpace.s16 : 0,
            onTap: rows[i].onTap,
          ),
          if (i < rows.length - 1)
            Divider(
              height: 1,
              thickness: 1,
              indent: boxed ? StudentHomeSpace.s16 : 0,
              endIndent: boxed ? StudentHomeSpace.s16 : 0,
              color: borderColor,
            ),
        ],
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          'الخدمات',
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: StudentHomeType.heading,
            fontWeight: FontWeight.w700,
            color: c.textPrimary,
          ),
        ),
        const SizedBox(height: StudentHomeSpace.s12),
        if (boxed)
          Material(
            color: c.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: borderColor, width: 1),
            ),
            clipBehavior: Clip.antiAlias,
            child: list,
          )
        else
          list,
      ],
    );
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.horizontalPadding,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final double horizontalPadding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: horizontalPadding,
            vertical: StudentHomeSpace.s12,
          ),
          child: Row(
            children: <Widget>[
              Icon(icon, size: 22, color: c.primary),
              const SizedBox(width: StudentHomeSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: StudentHomeType.body,
                        fontWeight: FontWeight.w600,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: StudentHomeSpace.s4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.fontFamily,
                        fontSize: StudentHomeType.meta,
                        fontWeight: FontWeight.w400,
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: StudentHomeSpace.s8),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: c.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared hero content rendered on dark navy (Variant A) or frosted glass over
/// deep navy (Variant B). Teal is used strictly for progress and completion.
class StudentHomeAssessmentHeroContent extends StatelessWidget {
  const StudentHomeAssessmentHeroContent({
    super.key,
    required this.data,
    required this.onPrimaryAction,
  });

  final StudentHomeData data;
  final VoidCallback onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final bool isComplete = data.assessmentCompleted;
    final double progress =
        (data.answeredQuestions / data.totalQuestions).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            if (isComplete) ...<Widget>[
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: c.onPrimary,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  size: 22,
                  color: c.accent,
                ),
              ),
              const SizedBox(width: StudentHomeSpace.s8),
            ],
            Expanded(
              child: Text(
                isComplete
                    ? 'اكتمل تقييم الميول الأكاديمي'
                    : 'استكمل تقييم الميول الأكاديمي',
                style: TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: StudentHomeType.heading,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                  color: c.onPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: StudentHomeSpace.s8),
        Text(
          isComplete
              ? 'أصبحت توصيات التخصصات جاهزة للمراجعة بناءً على إجاباتك.'
              : 'تبقّى ${data.remainingQuestions} من ${data.totalQuestions} أسئلة لإظهار توصياتك الأكاديمية.',
          style: TextStyle(
            fontFamily: AppTheme.fontFamily,
            fontSize: StudentHomeType.meta,
            fontWeight: FontWeight.w400,
            height: 1.5,
            color: c.onPrimary.withValues(alpha: 0.85),
          ),
        ),
        const SizedBox(height: StudentHomeSpace.s16),
        Row(
          children: <Widget>[
            Text(
              '${data.answeredQuestions} من ${data.totalQuestions} مكتملة',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: StudentHomeType.meta,
                fontWeight: FontWeight.w600,
                color: c.onPrimary.withValues(alpha: 0.9),
              ),
            ),
            const Spacer(),
            Text(
              '${data.assessmentPercent}%',
              style: TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: StudentHomeType.meta,
                fontWeight: FontWeight.w700,
                color: c.onPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: StudentHomeSpace.s8),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: Container(
            height: 8,
            width: double.infinity,
            color: c.onPrimary.withValues(alpha: 0.92),
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: progress,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: c.accent,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: StudentHomeSpace.s24),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: onPrimaryAction,
            style: FilledButton.styleFrom(
              backgroundColor: c.onPrimary,
              foregroundColor: c.primary,
              minimumSize: const Size(double.infinity, 48),
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: StudentHomeSpace.s16,
                vertical: StudentHomeSpace.s12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle: const TextStyle(
                fontFamily: AppTheme.fontFamily,
                fontSize: StudentHomeType.body,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(isComplete ? 'عرض نتيجة التقييم' : 'متابعة التقييم'),
                const SizedBox(width: StudentHomeSpace.s8),
                const Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
