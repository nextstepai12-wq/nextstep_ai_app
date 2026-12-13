import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:nextstep_ai_app/core/theming/app_theme.dart';
import 'package:nextstep_ai_app/core/widgets/app_badge.dart';
import 'package:nextstep_ai_app/core/widgets/app_buttons.dart';
import 'package:nextstep_ai_app/core/widgets/app_card.dart';
import 'package:nextstep_ai_app/core/widgets/app_page_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_responsive.dart';
import 'package:nextstep_ai_app/core/widgets/app_section_header.dart';
import 'package:nextstep_ai_app/core/widgets/app_states.dart';
import 'package:nextstep_ai_app/core/widgets/glass_background.dart';

import '../../logic/training_center_bloc/training_center_bloc.dart';

class TrainingCenterDetailsScreen extends StatelessWidget {
  final String centerId;

  const TrainingCenterDetailsScreen({super.key, required this.centerId});

  @override
  Widget build(BuildContext context) {
    final AppColors c = context.appColors;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? c.background : GlassBackground.lightCanvas,
      body: GlassBackground(
        showTopCircle: false,
        child: Column(
          children: <Widget>[
          const AppPageHeader(title: 'تفاصيل المركز'),
          Expanded(
            child: BlocBuilder<TrainingCenterBloc, TrainingCenterState>(
              builder: (context, state) {
                if (state is TrainingCenterLoading) {
                  return const AppLoadingState(
                    message: 'جاري تحميل البيانات...',
                  );
                }

                if (state is TrainingCenterDetailsLoaded) {
                  return _buildCenterDetails(context, state.center);
                }

                if (state is TrainingCenterLoaded) {
                  final center = state.centers.firstWhere(
                    (c) => c.id == centerId,
                    orElse: () => state.centers.first,
                  );
                  return _buildCenterDetails(context, center);
                }

                if (state is TrainingCenterError) {
                  return AppErrorState(
                    message: state.message,
                    onRetry: () => context
                        .read<TrainingCenterBloc>()
                        .add(LoadTrainingCenterDetails(centerId)),
                  );
                }

                return const AppEmptyState(
                  title: 'لا توجد بيانات',
                  message: 'لم يتم العثور على تفاصيل لهذا المركز.',
                );
              },
            ),
          ),
        ],
        ),
      ),
    );
  }

  Widget _buildCenterDetails(BuildContext context, dynamic center) {
    final AppColors c = context.appColors;
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: AppPageBody(
        maxWidth: AppLayout.maxReadingWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppCard(
              child: Column(
                children: <Widget>[
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: c.primarySoft,
                    backgroundImage: center.logoUrl != null
                        ? NetworkImage(center.logoUrl!)
                        : null,
                    child: center.logoUrl == null
                        ? Icon(
                            Icons.business,
                            size: 50,
                            color: c.textHint,
                          )
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    center.name,
                    textAlign: TextAlign.center,
                    style: context.textStyles.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.md,
                    runSpacing: AppSpacing.xs,
                    children: <Widget>[
                      if (center.rating != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.star_rounded,
                              color: c.warning,
                              size: 18,
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            Text(
                              center.rating.toStringAsFixed(1),
                              style: context.textStyles.labelLarge,
                            ),
                          ],
                        ),
                      if (center.studentCount != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.people_rounded,
                              color: c.primary,
                              size: 18,
                            ),
                            const SizedBox(width: AppSpacing.xxs),
                            Text(
                              '${center.studentCount} طالب',
                              style: context.textStyles.labelLarge,
                            ),
                          ],
                        ),
                      if (center.isVerified)
                        const AppBadge(
                          label: 'مركز معتمد',
                          tone: AppBadgeTone.success,
                          icon: Icons.verified_rounded,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (center.description != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const AppSectionHeader(
                      title: 'الوصف',
                      icon: Icons.description_outlined,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      center.description!,
                      style: context.textStyles.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
            if (center.address != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const AppSectionHeader(
                      title: 'العنوان',
                      icon: Icons.location_on_outlined,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _infoRow(
                      context,
                      icon: Icons.location_on_rounded,
                      text: center.address!,
                    ),
                  ],
                ),
              ),
            ],
            if (center.phone != null || center.email != null) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const AppSectionHeader(
                      title: 'معلومات الاتصال',
                      icon: Icons.contact_phone_outlined,
                    ),
                    if (center.phone != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.xs),
                      _infoRow(
                        context,
                        icon: Icons.phone_rounded,
                        text: center.phone!,
                      ),
                    ],
                    if (center.email != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.xs),
                      _infoRow(
                        context,
                        icon: Icons.email_rounded,
                        text: center.email!,
                      ),
                    ],
                  ],
                ),
              ),
            ],
            if (center.specialties != null &&
                center.specialties!.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const AppSectionHeader(
                      title: 'التخصصات',
                      icon: Icons.category_outlined,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: center.specialties!.map<Widget>((specialty) {
                        return AppBadge(
                          label: specialty,
                          tone: AppBadgeTone.brand,
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            AppPrimaryButton(
              label: 'عرض برامج المركز',
              icon: Icons.menu_book_rounded,
              onPressed: () {
                context.push(
                  '/training-center/programs',
                  extra: <String, dynamic>{'centerId': center.id},
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
    BuildContext context, {
    required IconData icon,
    required String text,
  }) {
    final AppColors c = context.appColors;
    return Row(
      children: <Widget>[
        Icon(icon, color: c.textSecondary, size: 20),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(text, style: context.textStyles.bodyMedium),
        ),
      ],
    );
  }
}
